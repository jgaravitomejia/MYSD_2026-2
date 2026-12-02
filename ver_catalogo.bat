@echo off
set PGCLIENTENCODING=UTF8
set /p PGPASSWORD=Clave de postgres: 
"C:\Program Files\PostgreSQL\18\bin\psql" -U postgres -d pytar_shop -At -c "SELECT pagina FROM VW_CATALOGO_HTML" > "%TEMP%\catalogo.html"
start "" "%TEMP%\catalogo.html"