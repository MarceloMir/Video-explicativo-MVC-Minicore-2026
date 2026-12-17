# MiniCore de comisiones de ventas

Aplicación académica desarrollada con ASP.NET Web Forms, Visual Basic y .NET Framework 4.8. Permite filtrar ventas por fecha, agruparlas por vendedor y calcular la comisión según la regla asignada.

## Video explicativo

[Ver el video del proyecto en YouTube](https://youtu.be/i0b_QwAeKmg)

## Requisitos

- Windows y Visual Studio Code.
- Visual Studio o Visual Studio Build Tools con las herramientas de desarrollo web.
- .NET Framework 4.8 Developer Pack.
- IIS Express y SQL Server Express LocalDB.

## Ejecución local

1. Abre la carpeta del proyecto en VS Code.
2. Ejecuta la tarea `Iniciar MiniCore` desde **Terminal → Run Build Task** o usa PowerShell.

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Iniciar.ps1
   ```

3. Abre [http://localhost:5080/Default.aspx](http://localhost:5080/Default.aspx).
4. Presiona `Ctrl+C` en la terminal para detener IIS Express.

El script inicializa la base `MiniCoreComisiones` en `(localdb)\MSSQLLocalDB`, agrega los datos de ejemplo que falten, compila el proyecto e inicia IIS Express. La conexión se configura en `Web/Web.config`.

## Estructura

- `Web/Default.aspx` y `Web/Default.aspx.vb` contienen la interfaz y los eventos de la página.
- `Web/Modelos/` contiene el modelo del reporte.
- `Web/Datos/` consulta SQL Server mediante parámetros.
- `Web/Servicios/` valida el rango y calcula las comisiones.
- `BaseDatos/Inicializar.sql` crea las tablas, sus relaciones y los datos de ejemplo.
- `scripts/` contiene los comandos de inicialización, compilación, ejecución y verificación.

## Cálculo

`Vendedor` referencia una fila de `Reglas` mediante `ReglaId`. Cada fila de `Ventas` referencia un vendedor mediante `VendedorId` y registra la fecha y el monto en USD.

El rango incluye ambas fechas. La comisión de cada vendedor es el total de ventas multiplicado por el porcentaje de su regla actual y dividido entre 100. El resultado se redondea a dos decimales. Solo aparecen vendedores con ventas en el período.

Con el rango del 2 al 26 de junio de 2026, los datos de ejemplo suman USD 530 en ventas y USD 56 en comisiones.

## Verificación

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Verificar.ps1
```

La prueba inicia IIS Express temporalmente en el puerto 5081 y comprueba las comisiones, los límites del rango, un período sin ventas y las fechas invertidas. Requiere los datos de ejemplo originales.

## Publicación

Para publicar se necesita un servidor Windows con IIS y ASP.NET .NET Framework 4.8, además de un servidor SQL Server accesible desde la aplicación. Compila en modo Release, configura la aplicación de IIS con CLR v4 en modo integrado y ajusta la conexión de `Web/Web.config` al entorno de destino. Inicializa la base de datos antes de usar la aplicación. Mantén las credenciales de producción fuera de Git.

## Recursos de consulta

- [ASP.NET Core en .NET](https://dotnet.microsoft.com/es-es/apps/aspnet) ofrece una introducción general a ASP.NET Core.
- [Crear un proyecto Web Forms](https://learn.microsoft.com/es-es/aspnet/web-forms/overview/getting-started/getting-started-with-aspnet-45-web-forms/create-the-project) explica la estructura de un proyecto ASP.NET Web Forms.
