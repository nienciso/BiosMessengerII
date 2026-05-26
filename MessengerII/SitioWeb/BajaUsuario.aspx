<%@ Page Language="C#" AutoEventWireup="true" MasterPageFile="~/MP.master" CodeFile="BajaUsuario.aspx.cs" Inherits="BajaUsuario" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Baja de Usuario</title>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h2>Baja Usuario</h2>

    <table>
        <tr>
            <td>¿Seguro desea eliminar su usuario?</td>
        </tr>
        <tr>
            <td style="padding-top:10px">
                <asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="btnEliminar_Click" />
                &nbsp;&nbsp;
                <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CausesValidation="false"
                            PostBackUrl="~/PaginaPrincipal.aspx" OnClick="btnCancelar_Click" />
            </td>
        </tr>
    </table>

    <br />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>

</asp:Content>
