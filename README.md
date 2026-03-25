# Paquexpress 📦

App móvil para agentes de entrega - Flutter + FastAPI + MySQL

## Requisitos
- Python 3.x
- Flutter SDK
- XAMPP (MySQL)

## Instalación

### 1. Base de datos
- Inicia XAMPP y abre phpMyAdmin
- Importa el archivo `database.sql`

### 2. API (FastAPI)
cd api
pip install fastapi uvicorn pymysql bcrypt python-multipart
uvicorn main:app --reload

### 3. App Flutter
cd app_flutter
flutter pub get
flutter run -d chrome

## Credenciales de prueba
- Email: juan@paquexpress.com
- Password: 1234
