from flask import Flask, jsonify, request
from wait_time_predictor import WaitTimePredictor
import os

app = Flask(__name__)
predictor = WaitTimePredictor()

@app.route('/predict-wait-time', methods=['POST'])
def predict_wait_time():
    data = request.get_json()
    branch_id = data.get('branch_id')
    queue_length = data.get('queue_length', 0)
    
    try:
        wait_time = predictor.predict_wait_time(branch_id, queue_length)
        return jsonify({
            'predicted_wait_minutes': round(wait_time, 1),
            'status': 'success'
        })
    except Exception as e:
        return jsonify({
            'error': str(e),
            'status': 'error'
        }), 500

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'healthy'})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)