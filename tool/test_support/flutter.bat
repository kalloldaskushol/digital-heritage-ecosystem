@echo off
echo Warning: synthetic Flutter/Gradle warning. 1>&2
if not "%HERITAGE_TEST_FLUTTER_EXIT%"=="0" echo FAILURE: synthetic build failure. 1>&2
exit /b %HERITAGE_TEST_FLUTTER_EXIT%
