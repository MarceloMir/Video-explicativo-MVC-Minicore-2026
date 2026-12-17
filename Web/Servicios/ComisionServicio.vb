Public Class ComisionServicio
    Private ReadOnly _repositorio As New ComisionRepositorio()

    Public Function Calcular(desde As DateTime, hasta As DateTime) As List(Of ResumenComision)
        If desde.Date > hasta.Date Then
            Throw New ArgumentException("La fecha inicial debe ser anterior o igual a la fecha final.")
        End If
        Dim resultados = _repositorio.Consultar(desde, hasta)
        For Each fila As ResumenComision In resultados
            fila.Comision = Decimal.Round(fila.TotalVentas * fila.Porcentaje / 100D, 2, MidpointRounding.AwayFromZero)
        Next
        Return resultados
    End Function
End Class
