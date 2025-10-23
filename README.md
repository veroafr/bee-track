# 🐝 BeeTrack  
### Seguimiento y Rastreo de Colmenas  

> 📱 Aplicación móvil desarrollada en **Flutter**, conectada a una **API PHP + MySQL (XAMPP)** para el registro y monitoreo de colmenas y mediciones de temperatura, humedad, actividad y peso.  

---

### 📖 Descripción del Proyecto

**BeeTrack** es una app diseñada para ayudar a apicultores y técnicos en el **seguimiento de la salud de sus colmenas**, permitiendo registrar colmenas, agregar mediciones, visualizar alertas automáticas basadas en estándares de calidad de la **Unión Europea**, y alternar entre modo **claro / oscuro**.

Su propósito es ofrecer una herramienta simple, funcional y moderna para mejorar la trazabilidad y calidad del control apícola.

---

## 🧠 Características principales

| Funcionalidad | Descripción |
|----------------|-------------|
| 🍯 **Gestión de Colmenas** | Alta, consulta y listado de colmenas con estado general. |
| 🌡️ **Registro de Mediciones** | Guarda temperatura, humedad, actividad y peso. |
| ⚠️ **Alertas Automáticas** | Indicadores visuales (🟢 OK / 🟡 Atención / 🔴 Crítico) basados en rangos de la UE. |
| 💾 **Persistencia de Datos** | Conexión completa a base de datos MySQL vía API PHP. |
| 🌞 / 🌙 **Modo Claro y Oscuro** | El usuario puede elegir el tema y se guarda su preferencia. |
| 🎨 **Diseño Material 3** | Interfaz moderna, limpia y responsiva. |

---

## 🧩 Tecnologías utilizadas

| Tecnología | Uso |
|-------------|-----|
| **Flutter 3.9+** | Interfaz móvil multiplataforma |
| **Dart** | Lógica de la aplicación |
| **PHP 8+** | Backend de la API REST |
| **MySQL (XAMPP)** | Base de datos local |
| **SharedPreferences** | Guardado local de configuración |
| **HTTP** | Conexión entre Flutter ↔ PHP |

---

## ⚙️ Requisitos previos

- [Flutter SDK 3.9 o superior](https://docs.flutter.dev/get-started/install)  
- [XAMPP con Apache y MySQL activos](https://www.apachefriends.org/es/index.html)  
- Editor de código (Visual Studio Code recomendado)  
- Android Studio (para emulador o dispositivo físico)

---

## 🧱 Instalación y configuración

### 1️⃣ Clonar el proyecto
```bash
git clone https://github.com/tu_usuario/beetrack.git
cd beetrack
```

### 2️⃣ Instalar dependencias
```bash
flutter pub get
```

### 3️⃣ Configurar base de datos MySQL

En **phpMyAdmin**, crea la base de datos `beetrack_db` y ejecuta:

```sql
CREATE DATABASE beetrack_db;
USE beetrack_db;

CREATE TABLE hives (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  location VARCHAR(100),
  notes TEXT,
  status ENUM('OK','WARN','FAIL') DEFAULT 'OK'
);

CREATE TABLE readings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  hive_id INT,
  temperature FLOAT,
  humidity FLOAT,
  activity INT,
  weight FLOAT,
  date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (hive_id) REFERENCES hives(id) ON DELETE CASCADE
);
```

### 4️⃣ Configurar API PHP

En tu carpeta `C:\xampp\htdocs\beetrack_api\`, coloca los siguientes archivos:

- `db_connect.php`
- `get_hives.php`
- `add_hive.php`
- `get_readings.php`
- `add_reading.php`

> Luego, asegurate de que puedas acceder en tu navegador a:  
> 👉 [http://localhost/beetrack_api/get_hives.php](http://localhost/beetrack_api/get_hives.php)

### 5️⃣ Configurar conexión en Flutter

📄 `lib/utils/api_config.dart`

```dart
const String apiBaseUrl = "http://10.0.2.2/beetrack_api"; // Emulador Android
// const String apiBaseUrl = "http://localhost/beetrack_api"; // Flutter Web
// const String apiBaseUrl = "http://192.168.X.X/beetrack_api"; // Celular físico
```

### 6️⃣ Ejecutar la app

```bash
flutter run
```

---

## 🗂️ Estructura del proyecto

```
lib/
 ├─ main.dart                    → Configuración global y temas
 ├─ models/
 │   ├─ hive_model.dart          → Clase Colmena
 │   └─ reading_model.dart       → Clase Medición
 ├─ screens/
 │   ├─ home_screen.dart         → Pantalla principal
 │   ├─ hives_screen.dart        → Lista de colmenas
 │   ├─ add_hive_screen.dart     → Formulario nueva colmena
 │   ├─ readings_screen.dart     → Mediciones de una colmena
 │   └─ add_reading_screen.dart  → Formulario nueva medición
 ├─ services/
 │   └─ api_service.dart         → Conexión HTTP con API PHP
 └─ utils/
     ├─ api_config.dart          → URL base de la API
     └─ data_store.dart          → Persistencia de tema (SharedPreferences)
```

---

## 📊 Parámetros de referencia (UE)

| Parámetro | Ideal | Límite aceptado | Estado crítico |
|------------|--------|----------------|----------------|
| Humedad (%) | 17–18 | ≤ 20 | > 20 |
| Temperatura (°C) | 32–36 | ≤ 38 | > 38 |
| Actividad | ≥ 60 | ≥ 60 | < 60 |
| Peso (kg) | Variable | – | Pérdida súbita = alerta |

---

## 🌈 Ejemplo visual

| Estado | Color | Descripción |
|--------|--------|-------------|
| 🟢 OK | Verde | Valores normales |
| 🟡 Atención | Naranja | Cercano al límite |
| 🔴 Crítico | Rojo | Riesgo para la colmena |

---

## 🧭 Futuras mejoras

- 📡 Sincronización en la nube (Firebase / Supabase).  
- 📱 Notificaciones automáticas de alertas.  
- 🧬 Panel web administrativo.  
- 🗺️ Geolocalización de apiarios.  
- 📈 Gráficos de evolución (temperatura y humedad).  
- 🌍 Modo multilingüe (ES / PT / EN).  

---

## 👩‍💻 Autores

**Desarrollado por:**  
👩‍💻 *Verónica Ferreira Ramos*  
Estudiante de Análisis y Desarrollo de Sistemas – IFSUL  

---

Instituto Federal Sul-Riograndense (IFSUL)  

---

## 🐝 Licencia

Este proyecto se distribuye bajo la licencia **MIT**, de libre uso y modificación con fines educativos.
