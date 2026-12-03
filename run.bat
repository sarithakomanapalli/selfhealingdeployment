@echo off
cd /d "%~dp0"
echo Building image...
docker build -t self-healing . || goto :fail
docker rm -f self-healing-container > nul 2>&1
echo Starting container...
docker run -d --name self-healing-container -p 8080:80 self-healing || goto :fail
echo.
echo Running at http://localhost:8080
start http://localhost:8080
exit /b 0
:fail
echo Failed. Make sure Docker Desktop is running.
exit /b 1
