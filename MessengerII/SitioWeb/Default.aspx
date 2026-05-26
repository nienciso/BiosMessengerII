<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="_Default" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Inicio de sesión</title>
</head>
<body>
<form id="form1" runat="server">
    <h2>Inicio de sesión</h2>

    <table>
        <tr>
            <td>Usuario:</td>
            <td><asp:TextBox ID="TxtUsuario" runat="server" /></td>
        </tr>
        <tr>
            <td>Contraseña:</td>
            <td><asp:TextBox ID="TxtPass" runat="server" TextMode="Password" /></td>
        </tr>
        <tr>
            <td colspan="2" style="padding-top:10px">
                <asp:Button ID="BtnLogin" runat="server" Text="Ingresar" OnClick="BtnLogin_OnClick" />
                    <asp:Button ID="BtnAlta" runat="server" Text="Registrarse" OnClick="BtnAlta_Click" />
            </td>
        </tr>
    </table>

    <hr />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
    <hr />
 
    <h3>Estadísticas del sitio</h3>

    <asp:Panel ID="pnlEstadisticas" runat="server" Visible="true">
        <table>
            <tr>
                <td><strong>Usuarios en el sistema:</strong></td>
                <td><asp:Label ID="lblCantUsuarios" runat="server" /></td>
            </tr>
            <tr>
                <td><strong>Mensajes enviados:</strong></td>
                <td><asp:Label ID="lblCantMensajes" runat="server" /></td>
            </tr>
            <tr>
                <td><strong>Mails por categoría:</strong></td>
                <td><asp:Label ID="lblPorCategoria" runat="server" /></td>
            </tr>
            <tr>
                <td><strong>Mails con más de 5 receptores:</strong></td>
                <td><asp:Label ID="lblMails" runat="server" /></td>
            </tr>
        </table>
    </asp:Panel>

</form>
</body>
</html>
