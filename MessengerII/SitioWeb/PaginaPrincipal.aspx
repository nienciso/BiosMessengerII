<%@ Page Language="C#" AutoEventWireup="true" CodeFile="PaginaPrincipal.aspx.cs" Inherits="Pagina_Principal" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Página Principal</title>
    <style>
        body {
            font-family: Arial;
            background-color: #f0f0f0;
            text-align: center;
            margin-top: 60px;
        }
        h1 {
            color: #333;
        }
        .menu {
            background-color: white;
            display: inline-block;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 10px gray;
        }
        .menu a {
            display: block;
            margin: 10px auto;
            padding: 10px;
            background-color: #4287f5;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            width: 250px;
        }
        .menu a:hover {
            background-color: #2c5fc1;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <h1>Menú Principal</h1>
        <div class="menu">
            <asp:HyperLink ID="lnkAltaUsuario" runat="server" NavigateUrl="AltaUsuario.aspx" Text="Alta de Usuario" />
            <asp:HyperLink ID="lnkBajaUsuario" runat="server" NavigateUrl="BajaUsuario.aspx" Text="Baja de Usuario" />
            <asp:HyperLink ID="lnkModificarContrasena" runat="server" NavigateUrl="ModificarContraseñaUsuario.aspx" Text="Modificar Contraseña" />
            <asp:HyperLink ID="lnkABMCategorias" runat="server" NavigateUrl="ABMCategorias.aspx" Text="ABM Categorías" />
            <asp:HyperLink ID="lnkAltaMensaje" runat="server" NavigateUrl="AltaMensaje.aspx" Text="Alta de Mensaje" />
            <asp:HyperLink ID="lnkBandejaEntrada" runat="server" NavigateUrl="BandejaDeEntrada.aspx" Text="Bandeja de Entrada" />
            <asp:HyperLink ID="lnkBandejaSalida" runat="server" NavigateUrl="BandejaDeSalida.aspx" Text="Bandeja de Salida" />
        </div>
    </form>
</body>
</html>
