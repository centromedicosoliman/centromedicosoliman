# 🏥 Centro Médico del Este y Especialidades — Sitio Web

**Clínica Soliman** · Santo Domingo Este, República Dominicana

---

## 📁 Estructura del proyecto

```
clinica-soliman/
├── index.html                  ← Landing page principal
├── verificar.html              ← Portal de verificación de resultados
├── admin/
│   ├── login.php               ← Acceso del laboratorio
│   └── panel.php               ← Panel para registrar análisis
├── api/
│   └── resultados.php          ← Endpoint que consulta la BD
├── assets/
│   ├── logo.png
│   └── favicon.ico
├── bd/
│   └── clinica_soliman.sql     ← Script para crear la base de datos
└── README.md
```

---

## ⚙️ Instalación con XAMPP

### 1. Clonar el repositorio
```bash
git clone https://github.com/TU-USUARIO/clinica-soliman.git
cd clinica-soliman
```

### 2. Copiar a XAMPP
Copiar la carpeta del proyecto dentro de:
```
C:\xampp\htdocs\clinica-soliman\    (Windows)
/Applications/XAMPP/htdocs/clinica-soliman/    (macOS)
```

### 3. Crear la base de datos
1. Abrir XAMPP → Iniciar **Apache** y **MySQL**
2. Ir a `http://localhost/phpmyadmin`
3. Crear base de datos: `clinica_soliman`
4. Importar el archivo `bd/clinica_soliman.sql`

### 4. Acceder al sitio
- **Landing:** `http://localhost/clinica-soliman/`
- **Verificar resultados:** `http://localhost/clinica-soliman/verificar.html`
- **Admin laboratorio:** `http://localhost/clinica-soliman/admin/`

---

## 🗄️ Base de datos

### Tablas principales

**`pacientes`** — Información del paciente  
**`muestras`** — Cada orden de análisis (con código CSL único)  
**`grupos_examen`** — Grupos de pruebas (Hemograma, Química, etc.)  
**`resultados`** — Valores individuales de cada prueba  
**`usuarios`** — Acceso al panel de administración  

---

## 🔌 Conectar el frontend al backend

En `verificar.html`, busca este comentario:

```javascript
// ── En producción: reemplazar este bloque con fetch a PHP ──
// fetch('api/resultados.php?codigo=' + encodeURIComponent(code))
//   .then(r => r.json()).then(data => renderResults(data))
//   .catch(() => showAlert('Error de conexión', 'error'));
```

Descomenta esas líneas y elimina el bloque de `mockData` y `setTimeout`.

---

## 🌐 Subir a GitHub

```bash
git init
git add .
git commit -m "Initial commit - Clínica Soliman website"
git branch -M main
git remote add origin https://github.com/TU-USUARIO/clinica-soliman.git
git push -u origin main
```

---

## 📋 Próximos archivos a desarrollar

- [ ] `api/resultados.php` — Consulta BD por código de muestra
- [ ] `admin/login.php` — Autenticación del laboratorio  
- [ ] `admin/panel.php` — Formulario para registrar análisis
- [ ] `bd/clinica_soliman.sql` — Script completo de base de datos
- [ ] Sistema de generación de PDF de resultados
