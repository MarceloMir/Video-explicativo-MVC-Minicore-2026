<%@ Page Language="VB" AutoEventWireup="false" CodeBehind="Default.aspx.vb" Inherits="MiniCoreComisiones._Default" %>
<!DOCTYPE html>
<html lang="es">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Comisiones de ventas | MiniCore</title>
    <link rel="stylesheet" href="Content/Site.css" />
</head>
<body>
    <form id="formulario" runat="server">
        <header class="topbar">
            <div class="shell brand"><span class="brand-mark" aria-hidden="true">M</span><span>MiniCore <span class="brand-divider">/</span> Comisiones</span></div>
        </header>
        <main class="shell">
            <section class="intro" aria-labelledby="titulo">
                <p class="eyebrow">REPORTE DE VENTAS</p>
                <h1 id="titulo">Comisiones por período</h1>
                <p class="lead">Consulta las ventas de cada vendedor y calcula su comisión según la regla asignada.</p>
            </section>
            <section class="card filter" aria-labelledby="filtro-titulo">
                <h2 id="filtro-titulo">Filtrar ventas</h2>
                <div class="fields">
                    <div class="field">
                        <asp:Label runat="server" AssociatedControlID="txtDesde" Text="Desde" />
                        <asp:TextBox ID="txtDesde" runat="server" TextMode="Date" />
                    </div>
                    <div class="field">
                        <asp:Label runat="server" AssociatedControlID="txtHasta" Text="Hasta" />
                        <asp:TextBox ID="txtHasta" runat="server" TextMode="Date" />
                    </div>
                    <asp:Button ID="btnBuscar" runat="server" Text="Calcular comisiones" CssClass="button" OnClick="Buscar_Click" />
                </div>
                <p class="hint">El rango incluye las fechas inicial y final.</p>
                <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert" role="alert">
                    <asp:Literal ID="litError" runat="server" Mode="Encode" />
                </asp:Panel>
            </section>
            <asp:Panel ID="pnlResultados" runat="server" Visible="false" CssClass="results">
                <div class="section-heading"><div><p class="eyebrow">RESULTADOS</p><h2>Resumen por vendedor</h2></div></div>
                <div class="metrics">
                    <div class="metric"><span>Vendedores con ventas</span><strong><asp:Literal ID="litVendedores" runat="server" /></strong></div>
                    <div class="metric"><span>Ventas totales (USD)</span><strong><asp:Literal ID="litVentas" runat="server" /></strong></div>
                    <div class="metric highlight"><span>Comisiones (USD)</span><strong><asp:Literal ID="litComisiones" runat="server" /></strong></div>
                </div>
                <div class="table-wrap">
                    <asp:GridView ID="gvComisiones" runat="server" AutoGenerateColumns="false" CssClass="report-table" GridLines="None" UseAccessibleHeader="true" EmptyDataText="No hay ventas en el período seleccionado.">
                        <Columns>
                            <asp:BoundField DataField="Vendedor" HeaderText="Vendedor" />
                            <asp:BoundField DataField="Regla" HeaderText="Regla" />
                            <asp:BoundField DataField="Porcentaje" HeaderText="Porcentaje" DataFormatString="{0:N2} %" />
                            <asp:BoundField DataField="CantidadVentas" HeaderText="Número de ventas" />
                            <asp:BoundField DataField="TotalVentas" HeaderText="Ventas (USD)" DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="Comision" HeaderText="Comisión (USD)" DataFormatString="{0:N2}" />
                        </Columns>
                    </asp:GridView>
                </div>
            </asp:Panel>
        </main>
        <footer class="shell footer">MiniCore · Reporte académico de comisiones</footer>
    </form>
</body>
</html>
