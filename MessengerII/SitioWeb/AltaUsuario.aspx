<%@ Page Language="C#" AutoEventWireup="true" CodeFile="AltaUsuario.aspx.cs" Inherits="AltaUsuario" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Alta de Usuario</title>
    <style type="text/css">
        .style4 { text-align: center; }
        table { width: 50%; margin: 0 auto; border-collapse: collapse; }
        td { padding: 6px; }
        h2 { text-align: center; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <h2>Alta de Usuario</h2>
            <table>
                <tr>
                    <td>Usuario:</td>
                    <td><asp:TextBox ID="txtUsuario" runat="server" Width="220px" /></td>
                </tr>
                <tr>
                    <td>Contraseña:</td>
                    <td><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" Width="220px" MaxLength="8" /></td>
                </tr>
                <tr>
                    <td>Nombre completo:</td>
                    <td><asp:TextBox ID="txtNombre" runat="server" Width="220px" /></td>
                </tr>
                <tr>
                    <td>Fecha de nacimiento (yyyyMMdd):</td>
                    <td><asp:TextBox ID="txtFechaNac" runat="server" Width="220px" MaxLength="10" /></td>
                </tr>
                <tr>
                    <td>Email:</td>
                    <td><asp:TextBox ID="txtEmail" runat="server" Width="220px" /></td>
                </tr>
                <tr>
                    <td colspan="2" class="style4">
                        <br />
                        <asp:Button ID="btnCrear" runat="server" Text="Crear usuario" Width="140px" OnClick="btnCrear_Click" />
                        &nbsp;&nbsp;
                        <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" Width="100px" CausesValidation="false" OnClick="btnLimpiar_Click" />
                    </td>
                </tr>
            </table>
            <br />
            <div class="style4">
                <asp:Label ID="lblError" runat="server" ForeColor="Red" Width="480px" />
            </div>
        </div>
    </form>
</body>
</html>
