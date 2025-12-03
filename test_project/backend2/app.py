#!/usr/bin/env python3
"""
Backend Server 2
Returns "Бэкенд 2" for all requests
"""

from flask import Flask, Response, render_template_string, request
import socket
import time
import os
from prometheus_flask_exporter import PrometheusMetrics

# Инициализация приложения
app = Flask(__name__)
metrics = PrometheusMetrics(app)

# Статические метрики
metrics.info('backend_info', 'Backend 2 Application Info', 
             version='1.0', backend_id='backend2')

# Счетчики для метрик
request_counter = 0
start_time = time.time()

@app.route('/')
def home():
    """Главная страница - возвращает 'Бэкенд 2'"""
    global request_counter
    request_counter += 1
    
    hostname = socket.gethostname()
    client_ip = request.remote_addr
    
    html = f"""
    <!DOCTYPE html>
    <html>
    <head>
        <title>Backend 2</title>
        <style>
            body {{
                font-family: Arial, sans-serif;
                margin: 40px;
                background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
                color: white;
                text-align: center;
            }}
            .container {{
                background: rgba(255, 255, 255, 0.1);
                padding: 40px;
                border-radius: 20px;
                backdrop-filter: blur(10px);
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
                max-width: 600px;
                margin: 0 auto;
            }}
            h1 {{
                font-size: 48px;
                margin-bottom: 20px;
                color: #00ff88;
            }}
            .info {{
                background: rgba(255, 255, 255, 0.2);
                padding: 20px;
                border-radius: 10px;
                margin-top: 20px;
                text-align: left;
            }}
        </style>
    </head>
    <body>
        <div class="container">
            <h1>⚡ Бэкенд 2</h1>
            <p style="font-size: 20px; opacity: 0.9;">
                Обрабатывает ваш запрос №{request_counter}
            </p>
            
            <div class="info">
                <h3>📊 Информация о запросе:</h3>
                <p><strong>Клиент IP:</strong> {client_ip}</p>
                <p><strong>Хост:</strong> {hostname}</p>
                <p><strong>Время:</strong> {time.strftime('%Y-%m-%d %H:%M:%S')}</p>
                <p><strong>Всего запросов:</strong> {request_counter}</p>
            </div>
            
            <div style="margin-top: 30px; font-size: 14px; opacity: 0.7;">
                Powered by Flask | Load Balanced System
            </div>
        </div>
    </body>
    </html>
    """
    
    return Response(html, mimetype='text/html; charset=utf-8')

@app.route('/health')
def health():
    """Эндпоинт для проверки здоровья"""
    global request_counter, start_time
    
    uptime = time.time() - start_time
    
    # Проверяем доступность служб (всегда здоровы для примера)
    status = "healthy"
    http_code = 200
    
    response_data = {
        "status": status,
        "service": "backend2",
        "hostname": socket.gethostname(),
        "uptime": round(uptime, 2),
        "total_requests": request_counter,
        "timestamp": time.strftime('%Y-%m-%d %H:%M:%S')
    }
    
    return Response(
        f"OK\n{str(response_data)}",
        status=http_code,
        mimetype='text/plain'
    )

@app.route('/metrics')
def custom_metrics():
    """Кастомные метрики (в дополнение к prometheus-flask-exporter)"""
    global request_counter, start_time
    
    uptime = time.time() - start_time
    
    metrics_text = f"""
# HELP backend_requests_total Total number of requests
# TYPE backend_requests_total counter
backend_requests_total{{backend="backend2"}} {request_counter}

# HELP backend_uptime_seconds Service uptime in seconds
# TYPE backend_uptime_seconds gauge
backend_uptime_seconds{{backend="backend2"}} {uptime}

# HELP backend_info Backend server information
# TYPE backend_info gauge
backend_info{{backend="backend2", version="1.0"}} 1
"""
    
    return Response(metrics_text, mimetype='text/plain')

@app.route('/api/info')
def api_info():
    """JSON API для получения информации"""
    global request_counter, start_time
    
    info = {
        "backend": "backend2",
        "version": "1.0",
        "hostname": socket.gethostname(),
        "ip": socket.gethostbyname(socket.gethostname()),
        "requests_served": request_counter,
        "start_time": time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(start_time)),
        "current_time": time.strftime('%Y-%m-%d %H:%M:%S'),
        "status": "operational"
    }
    
    return info

@app.route('/api/headers')
def show_headers():
    """Показывает заголовки запроса (полезно для отладки балансировки)"""
    headers = dict(request.headers)
    return {
        "backend": "backend2",
        "client_ip": request.remote_addr,
        "headers": headers
    }

if __name__ == '__main__':
    print(f"🚀 Starting Backend 2 on {socket.gethostname()}")
    app.run(host='0.0.0.0', port=8080, debug=False)