# SafeQueue - Distributed Queue Management System

SafeQueue is a **Multi-Tier Distributed System** that eliminates physical waiting lines at high-traffic service centers like Home Affairs or the Post Office. It transforms traditional "take-a-number" paper systems into a digital, real-time platform allowing users to join queues remotely and wait safely from anywhere.

## 🏗️ System Architecture

| Component | Technology | Primary Role |
|-----------|------------|--------------|
| **Frontend** | Flutter | Cross-platform mobile UI (Android/iOS) with "Offline-First" capabilities |
| **Local Storage** | SQLite | Caches ticket data on phone so users don't lose their spot if they lose internet |
| **Real-time Sync** | Firebase | Acts as real-time message broker, pushing live queue updates to all users instantly |
| **Logic Authority** | Java (Spring Boot) | Handles secure ticket issuance, authentication, and database transactions |
| **Analytics** | Python | Processes historical queue data to predict wait times using mathematical models |
| **Primary Database** | PostgreSQL | Stores "Source of Truth" for branches and ticket history with ACID compliance |

## 🚀 Key Features

### 🔒 **Concurrency Control**
- **Pessimistic Locking** prevents duplicate ticket numbers
- **Database Transactions** ensure data consistency
- **Real-time Synchronization** across all devices

### 📱 **Offline-First Mobile App**
- **SQLite Local Storage** maintains ticket data without internet
- **Firebase Real-time Updates** when connected
- **Cross-platform** Flutter app (Android/iOS)

### 🧠 **Intelligent Wait Time Prediction**
- **Machine Learning** models analyze historical patterns
- **Real-time Adjustments** based on current queue length
- **Time-of-day and Day-of-week** pattern recognition

### ⚡ **Real-time Updates**
- **Firebase Firestore** for instant queue status updates
- **Live Notifications** when your turn approaches
- **Multi-device Synchronization**

## 📁 Project Structure

```
safe_queue/
├── safe_queue_backend/          # Java Spring Boot API
│   ├── src/main/java/com/safequeue/
│   │   ├── controller/          # REST API endpoints
│   │   ├── service/            # Business logic
│   │   ├── model/              # JPA entities
│   │   ├── repository/         # Data access layer
│   │   ├── dto/                # Data transfer objects
│   │   └── config/             # Firebase & security config
│   └── pom.xml                 # Maven dependencies
├── safe_queue_mobile/          # Flutter Mobile App
│   ├── lib/
│   │   ├── screens/            # UI screens
│   │   ├── services/           # API & Firebase services
│   │   └── data/local/         # SQLite database helper
│   └── pubspec.yaml            # Flutter dependencies
└── safe_queue_analytics/       # Python Analytics Service
    ├── wait_time_predictor.py  # ML prediction model
    ├── analytics_api.py        # Flask REST API
    └── requirements.txt        # Python dependencies
```

## 🛠️ Setup Instructions

### 1. **Database Setup (PostgreSQL)**
```sql
CREATE DATABASE safequeue_db;
CREATE USER safequeue_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE safequeue_db TO safequeue_user;
```

### 2. **Backend Setup (Java Spring Boot)**
```bash
cd safe_queue_backend
# Update application.properties with your database credentials
mvn clean install
mvn spring-boot:run
```

### 3. **Analytics Setup (Python)**
```bash
cd safe_queue_analytics
pip install -r requirements.txt
python analytics_api.py
```

### 4. **Mobile App Setup (Flutter)**
```bash
cd safe_queue_mobile
flutter pub get
flutter run
```

### 5. **Firebase Setup**
1. Create a Firebase project
2. Enable Firestore Database
3. Add your Firebase configuration to the Flutter app
4. Set up Firebase Admin SDK credentials for the Java backend

## 🔄 How It Works

### **Joining a Queue**
1. **User opens mobile app** → Selects service center
2. **Flutter app calls Java API** → `POST /api/queue/join/{branchId}`
3. **Java backend uses pessimistic locking** → Prevents duplicate tickets
4. **Ticket saved to PostgreSQL** → Source of truth
5. **Firebase updated** → Real-time sync to all devices
6. **SQLite caches ticket locally** → Offline access

### **Real-time Updates**
1. **Firebase Firestore streams** → Live queue status
2. **Flutter app listens** → Updates UI instantly
3. **Python analytics** → Predicts wait times
4. **Push notifications** → When turn approaches

### **Wait Time Prediction**
1. **Historical data analysis** → Time patterns, queue lengths
2. **Machine learning model** → Linear regression with feature scaling
3. **Real-time adjustments** → Current queue status
4. **Intelligent estimates** → 5-120 minute range

## 🔧 API Endpoints

### **Java Backend (Port 8080)**
- `POST /api/queue/join/{branchId}?userId={userId}` - Join queue
- `GET /api/queue/status/{branchId}` - Get queue status

### **Python Analytics (Port 5000)**
- `POST /predict-wait-time` - Get predicted wait time
- `GET /health` - Health check

## 🎯 Technical Highlights

### **Concurrency Solution**
```java
@Lock(LockModeType.PESSIMISTIC_WRITE)
@Query("SELECT b FROM Branch b WHERE b.id = :id")
Optional<Branch> findByIdWithLock(@Param("id") Long id);
```

### **Real-time Sync**
```java
Map<String, Object> update = new HashMap<>();
update.put("lastIssued", myNumber);
firestore.collection("live_queues").document(branchId.toString()).update(update);
```

### **Offline-First Storage**
```dart
Future<int> saveTicket(Map<String, dynamic> ticket) async {
  final db = await instance.database;
  return await db.insert('tickets', ticket);
}
```

### **ML Prediction**
```python
def predict_wait_time(self, branch_id, current_queue_length):
    features = np.array([[now.hour, now.weekday(), current_queue_length]])
    features_scaled = self.scaler.transform(features)
    return self.model.predict(features_scaled)[0]
```

## 🚀 Deployment

### **Production Considerations**
- **Load Balancing** for Java backend
- **Redis Caching** for frequently accessed data
- **Firebase Security Rules** for data protection
- **Docker Containerization** for easy deployment
- **CI/CD Pipeline** for automated deployments

### **Scaling Strategy**
- **Horizontal scaling** of Spring Boot instances
- **Database connection pooling**
- **Firebase automatic scaling**
- **CDN for mobile app distribution**

## 📊 Monitoring & Analytics

- **Queue performance metrics**
- **Wait time accuracy tracking**
- **User engagement analytics**
- **System health monitoring**

---

**SafeQueue** - Transforming waiting experiences through intelligent distributed systems. 🎯