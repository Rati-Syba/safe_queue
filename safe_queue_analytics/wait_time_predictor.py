import pandas as pd
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import StandardScaler
import psycopg2
from datetime import datetime, timedelta
import os
from dotenv import load_dotenv

load_dotenv()

class WaitTimePredictor:
    def __init__(self):
        self.model = LinearRegression()
        self.scaler = StandardScaler()
        self.is_trained = False
        
    def connect_db(self):
        return psycopg2.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            database=os.getenv('DB_NAME', 'safequeue_db'),
            user=os.getenv('DB_USER', 'postgres'),
            password=os.getenv('DB_PASSWORD', 'password')
        )
    
    def fetch_historical_data(self, branch_id, days=30):
        """Fetch historical queue data for training"""
        conn = self.connect_db()
        query = """
        SELECT 
            EXTRACT(HOUR FROM created_at) as hour_of_day,
            EXTRACT(DOW FROM created_at) as day_of_week,
            COUNT(*) as tickets_issued,
            AVG(EXTRACT(EPOCH FROM (completed_at - created_at))/60) as avg_wait_minutes
        FROM tickets 
        WHERE branch_id = %s 
        AND created_at >= %s 
        AND completed_at IS NOT NULL
        GROUP BY DATE(created_at), EXTRACT(HOUR FROM created_at), EXTRACT(DOW FROM created_at)
        """
        
        start_date = datetime.now() - timedelta(days=days)
        df = pd.read_sql(query, conn, params=[branch_id, start_date])
        conn.close()
        return df
    
    def train_model(self, branch_id):
        """Train the wait time prediction model"""
        df = self.fetch_historical_data(branch_id)
        
        if len(df) < 10:  # Need minimum data
            return False
            
        # Features: hour_of_day, day_of_week, tickets_issued
        X = df[['hour_of_day', 'day_of_week', 'tickets_issued']].values
        y = df['avg_wait_minutes'].values
        
        # Scale features
        X_scaled = self.scaler.fit_transform(X)
        
        # Train model
        self.model.fit(X_scaled, y)
        self.is_trained = True
        return True
    
    def predict_wait_time(self, branch_id, current_queue_length):
        """Predict wait time based on current conditions"""
        if not self.is_trained:
            if not self.train_model(branch_id):
                return 15  # Default fallback
        
        now = datetime.now()
        features = np.array([[
            now.hour,
            now.weekday(),
            current_queue_length
        ]])
        
        features_scaled = self.scaler.transform(features)
        predicted_wait = self.model.predict(features_scaled)[0]
        
        # Ensure reasonable bounds
        return max(5, min(120, predicted_wait))

if __name__ == "__main__":
    predictor = WaitTimePredictor()
    # Example usage
    wait_time = predictor.predict_wait_time(branch_id=1, current_queue_length=5)
    print(f"Predicted wait time: {wait_time:.1f} minutes")