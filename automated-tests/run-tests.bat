@echo off
rem Double-click to run the automated test suite with the portable Maven.
rem The application must be running (deploy\start.bat) before running tests.
setlocal
set "JAVA_HOME=C:\Program Files\Java\latest\jdk-27"
set "MVN=D:\Documents\qwen-agent\t0us7kicda\default\deploy\tools\apache-maven-3.9.16\bin\mvn.cmd"

if not exist "%MVN%" (
  echo Portable Maven not found: %MVN%
  pause
  exit /b 1
)

call "%MVN%" -B -ntp -f "%~dp0pom.xml" test
echo.
echo ==============================================
echo  Reports: %~dp0target\surefire-reports\
echo ==============================================
pause
endlocal
