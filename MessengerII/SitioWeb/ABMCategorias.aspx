<%@ Page Language="C#" AutoEventWireup="true"
    MasterPageFile="~/MP.master"
    CodeFile="ABMCategorias.aspx.cs"
    Inherits="ABMCategorias" %>

<asp:Content ID="ContentMain" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>ABM Categorías</h2>

    <table>
        <tr>
            <td>Código (3 letras):</td>
            <td><asp:TextBox ID="txtCodigo" runat="server" MaxLength="3" Width="120px" /></td>
        </tr>
        <tr>
            <td>Nombre:</td>
            <td><asp:TextBox ID="txtNombre" runat="server" Width="260px" /></td>
        </tr>
        <tr>
            <td colspan="2" style="padding-top:10px">
                <asp:Button ID="btnBuscar"  runat="server" Text="Buscar por Nombre" OnClick="btnBuscar_Click" />
                &nbsp;
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" OnClick="btnGuardar_Click" />
                &nbsp;
                <asp:Button ID="btnEliminar" runat="server" Text="Eliminar" OnClick="btnEliminar_Click" />
                &nbsp;
                <asp:Button ID="btnLimpiar"  runat="server" Text="Limpiar" CausesValidation="false" OnClick="btnLimpiar_Click" />
            </td>
        </tr>
    </table>

    <br />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
</asp:Content>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <title>ABM Categorías</title>
</asp:Content>
