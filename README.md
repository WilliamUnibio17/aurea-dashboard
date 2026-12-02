# ÁUREA Fashion Management
Prototipo funcional HTML/CSS/JavaScript, Supabase Auth y PostgreSQL. No requiere npm. No contiene datos reales ni credenciales.

## 1. Supabase
Crea un proyecto en https://supabase.com/dashboard. Abre SQL Editor y ejecuta schema.sql una vez. En Authentication > Users crea las cuentas con correo y contraseña, deshabilita registros públicos si no los necesitas. Por cada usuario inserta su UUID y rol en profiles mediante el SQL comentado al final del esquema. El propietario controla estos cambios desde Supabase. Configura las coordenadas del local y radio en store_settings; planned_hours es un valor de referencia, no una regla de nómina. Copia URL del proyecto y clave publicable a config.js. Nunca uses la clave service_role en el navegador.

## 2. Ejecutar localmente
Desde esta carpeta: `python -m http.server 8000`. Abre http://localhost:8000. La ubicación requiere permiso.

## 3. GitHub
Crea un repositorio privado llamado aurea-dashboard. Sube estos archivos a la raíz o usa Git:
```
git init
git add .
git commit -m "Initial dashboard"
git branch -M main
git remote add origin https://github.com/TU-USUARIO/aurea-dashboard.git
git push -u origin main
```
## 4. Netlify
En https://app.netlify.com/ importa el repositorio de GitHub. No uses comando de compilación; directorio publicado: `.`. Publica y abre la URL HTTPS. En Supabase Authentication URL Configuration añade la URL de Netlify como Site URL. Verifica login, filtros y registros reales. Puedes configurar un dominio propio en Netlify posteriormente.

## Límites y pruebas pendientes
No se ha conectado a una instancia real ni probado en producción. La geolocalización del navegador puede falsificarse y no garantiza presencia física; no almacena coordenadas personales. La jornada usa horas transcurridas sin descontar pausas, y las extras son estimaciones sobre una referencia configurable, no una liquidación legal. La sesión requiere volver a iniciar al expirar. La pantalla de personal es de consulta, el alta y cambio de rol se hacen en Supabase; no hay distinción operativa adicional entre admin y superadmin dentro de la interfaz. El inventario registra una fila por unidad física. El historial de cambios se conserva en sales_events; no hay facturación ni módulo de nómina. No hay gráficos, fotos de prendas, edición completa ni animación específica de scroll en esta versión. Antes de usar en negocio real, probar políticas RLS con cada rol, doble venta, doble entrada, salida sin entrada, ubicación fuera de radio, expiración de sesión y recuperación de contraseña.
