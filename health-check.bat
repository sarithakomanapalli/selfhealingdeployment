@echo off
set "PATH=%PATH%;C:\Users\User\AppData\Local\Programs\DockerDesktop\resources\bin"

echo Checking Self-Healing Deployment application...

docker inspect -f "{{.State.Running}}" self-healing-container | findstr /i "true" > nul

if not errorlevel 1 (
    curl.exe -f -s http://localhost:8080 > nul
    if not errorlevel 1 (
        echo HEALTH CHECK PASSED: Application is running.
        exit /b 0
    )
)

echo HEALTH CHECK FAILED: Attempting recovery...

"C:\Users\User\AppData\Local\Programs\DockerDesktop\resources\bin\docker.exe" start self-healing-container

ping -n 6 127.0.0.1 > nul
"C:\Users\User\AppData\Local\Programs\DockerDesktop\resources\bin\docker.exe" inspect -f "{{.State.Running}}" self-healing-container | findstr /i "true" > nul
if errorlevel 1 (
    echo RECOVERY FAILED: Container is not running.
    exit /b 1
)

curl.exe -f -s http://localhost:8080 > nul
if errorlevel 1 (
    echo RECOVERY FAILED: Application is unavailable.
    exit /b 1
)

echo RECOVERY SUCCESSFUL: Application is running again.
exit /b 0

"C:\Users\User\AppData\Local\Programs\DockerDesktop\resources\bin\docker.exe" start self-healing-container < nul
if errorlevel 1 (
    echo RECOVERY FAILED: Docker could not start the container.
    exit /b 1
)
if errorlevel 1 (
    echo RECOVERY FAILED: Docker could not start the container.
    exit /b 1
)

timeout /t 5 /nobreak > nul

curl.exe -f -s http://localhost:8080 > nul
if errorlevel 1 (
    echo RECOVERY FAILED: Application is still unavailable.
    exit /b 1
)

echo RECOVERY SUCCESSFUL: Application is running again.
exit /b 0