Imports System.Data.SqlClient
Imports System.Globalization
Imports System.Web.UI
Imports System.Web.UI.WebControls

Partial Public Class _Default
    Inherits Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            txtDesde.Text = "2026-06-02"
            txtHasta.Text = "2026-06-26"
            MostrarReporte(New DateTime(2026, 6, 2), New DateTime(2026, 6, 26))
        End If
    End Sub

    Protected Sub Buscar_Click(sender As Object, e As EventArgs)
        Dim desde As DateTime
        Dim hasta As DateTime
        If Not DateTime.TryParseExact(txtDesde.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, desde) OrElse
           Not DateTime.TryParseExact(txtHasta.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, hasta) Then
            MostrarError("Selecciona fechas válidas para consultar el reporte.")
            Return
        End If
        If desde > hasta Then
            MostrarError("La fecha inicial debe ser anterior o igual a la fecha final.")
            Return
        End If
        MostrarReporte(desde, hasta)
    End Sub

    Private Sub MostrarReporte(desde As DateTime, hasta As DateTime)
        pnlError.Visible = False
        Try
            Dim filas = New ComisionServicio().Calcular(desde, hasta)
            gvComisiones.DataSource = filas
            gvComisiones.DataBind()
            If gvComisiones.HeaderRow IsNot Nothing Then gvComisiones.HeaderRow.TableSection = TableRowSection.TableHeader

            Dim ventas As Decimal = 0D
            Dim comisiones As Decimal = 0D
            For Each fila As ResumenComision In filas
                ventas += fila.TotalVentas
                comisiones += fila.Comision
            Next
            litVendedores.Text = filas.Count.ToString(CultureInfo.CurrentCulture)
            litVentas.Text = ventas.ToString("N2", CultureInfo.CurrentCulture)
            litComisiones.Text = comisiones.ToString("N2", CultureInfo.CurrentCulture)
            pnlResultados.Visible = True
        Catch ex As SqlException
            Trace.Warn("Comisiones", "No se pudo consultar la base de datos.", ex)
            MostrarError("No se pudo consultar la base de datos. Revisa la conexión y ejecuta la inicialización indicada en el README.")
        End Try
    End Sub

    Private Sub MostrarError(mensaje As String)
        pnlResultados.Visible = False
        litError.Text = mensaje
        pnlError.Visible = True
    End Sub
End Class
