Imports System.Configuration
Imports System.Data
Imports System.Data.SqlClient

Public Class ComisionRepositorio
    Private ReadOnly _cadena As String

    Public Sub New()
        _cadena = ConfigurationManager.ConnectionStrings("ComisionesDb").ConnectionString
    End Sub

    Public Function Consultar(desde As DateTime, hasta As DateTime) As List(Of ResumenComision)
        Const sql As String = "SELECT ve.Id, ve.Nombre AS Vendedor, r.Nombre AS Regla, r.Porcentaje, " &
            "COUNT(*) AS CantidadVentas, SUM(v.Monto) AS TotalVentas " &
            "FROM Ventas AS v INNER JOIN Vendedor AS ve ON ve.Id = v.VendedorId " &
            "INNER JOIN Reglas AS r ON r.Id = ve.ReglaId " &
            "WHERE v.Fecha >= @Desde AND v.Fecha <= @Hasta " &
            "GROUP BY ve.Id, ve.Nombre, r.Nombre, r.Porcentaje ORDER BY ve.Nombre;"
        Dim resultados As New List(Of ResumenComision)()
        Using conexion As New SqlConnection(_cadena), comando As New SqlCommand(sql, conexion)
            comando.Parameters.Add("@Desde", SqlDbType.Date).Value = desde.Date
            comando.Parameters.Add("@Hasta", SqlDbType.Date).Value = hasta.Date
            conexion.Open()
            Using lector As SqlDataReader = comando.ExecuteReader()
                While lector.Read()
                    resultados.Add(New ResumenComision With {
                        .VendedorId = lector.GetInt32(0),
                        .Vendedor = lector.GetString(1),
                        .Regla = lector.GetString(2),
                        .Porcentaje = lector.GetDecimal(3),
                        .CantidadVentas = lector.GetInt32(4),
                        .TotalVentas = lector.GetDecimal(5)
                    })
                End While
            End Using
        End Using
        Return resultados
    End Function
End Class
