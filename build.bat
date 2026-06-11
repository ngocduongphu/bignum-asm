@echo off
echo [1/6] Bien dich io.asm...
nasm -f win32 io.asm -o io.o
if errorlevel 1 goto err

echo [2/6] Bien dich add.asm...
nasm -f win32 add.asm -o add.o
if errorlevel 1 goto err

echo [3/6] Bien dich sub.asm...
nasm -f win32 sub.asm -o sub.o
if errorlevel 1 goto err

echo [4/6] Bien dich mul.asm...
nasm -f win32 mul.asm -o mul.o
if errorlevel 1 goto err

echo [5/6] Bien dich fact.asm...
nasm -f win32 fact.asm -o fact.o
if errorlevel 1 goto err

echo [6/6] Bien dich main.asm...
nasm -f win32 main.asm -o main.o
if errorlevel 1 goto err

echo [LINK EXE] Tao bignum.exe...
gcc -m32 io.o add.o sub.o mul.o fact.o main.o -o bignum.exe
if errorlevel 1 goto err

echo.
echo [OK] Build thanh cong!
echo      bignum.exe  - chay console
goto end

:err
echo.
echo [FAIL] Build that bai! Xem loi o tren.
:end
pause