<%@ Page Language="C#" AutoEventWireup="true"
    MasterPageFile="~/MP.master"
    CodeFile="ModificarContraseñaUsuario.aspx.cs"
    Inherits="ModificarContraseñaUsuario" %>

<asp:Content ID="ContentMain" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Modificar Contraseña</h2>

    <table>
        <tr>
            <td>Contraseña actual:</td>
            <td><asp:TextBox ID="txtActual" runat="server" TextMode="Password" /></td>
        </tr>
        <tr>
            <td>Nueva contraseña:</td>
            <td><asp:TextBox ID="txtNueva" runat="server" TextMode="Password" MaxLength="8" /></td>
        </tr>
        <tr>
            <td>Repetir nueva:</td>
            <td><asp:TextBox ID="txtRepetir" runat="server" TextMode="Password" MaxLength="8" /></td>
        </tr>
        <tr>
            <td colspan="2" style="padding-top:10px">
                <asp:Button ID="btnCambiar" runat="server" Text="Cambiar" OnClick="btnCambiar_OnClick" />
            </td>
        </tr>
    </table>

    <br />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
</asp:Content>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <title>Modificar Contraseña</title>
</asp:Content>
