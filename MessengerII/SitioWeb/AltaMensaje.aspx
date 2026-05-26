<%@ Page Language="C#" AutoEventWireup="true" MasterPageFile="~/MP.master" CodeFile="AltaMensaje.aspx.cs" Inherits="AltaMensaje" %>

<asp:Content ID="ContentMain" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div>
        <h2>Alta Mensaje</h2>
        <br />
        <table align="center" style="width: 48%;">
            <tr>
                <td>Asunto:</td>
                <td>
                    <asp:TextBox ID="txtAsunto" runat="server" Width="260px"></asp:TextBox>
                </td>
                <td>&nbsp;</td>
            </tr>
            <tr>
                <td>Texto:</td>
                <td>
                    <asp:TextBox ID="txtTexto" runat="server" TextMode="MultiLine" Rows="4" Width="260px"></asp:TextBox>
                </td>
                <td>&nbsp;</td>
            </tr>
            <tr>
                <td>Categoría:</td>
                <td>
                    <asp:DropDownList ID="ddlCategoria" runat="server" Width="266px"></asp:DropDownList>
                </td>
                <td>&nbsp;</td>
            </tr>
            <tr>
                <td>Fecha caducidad:</td>
                <td>
                    <asp:TextBox ID="txtCaducidad" runat="server" Width="260px"></asp:TextBox>
                </td>
                <td>&nbsp;</td>
            </tr>
            <tr>
                <td>Usuarios destino:</td>
                <td>
                    <asp:TextBox ID="txtUsuariosDestino" runat="server" Width="260px"></asp:TextBox>
                </td>
                <td>&nbsp;</td>
            </tr>
            <tr>
                <td colspan="3" style="text-align:center;">
                    <br />
                    <asp:Button ID="btnEnviar" runat="server" Text="Enviar" Width="140px" OnClick="btnEnviar_Click" />
                    &nbsp;&nbsp;
                    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" Width="100px" CausesValidation="false" OnClick="btnLimpiar_Click" />
                </td>
            </tr>
        </table>
        <br />
        <asp:Label ID="lblError" runat="server" ForeColor="Red" Width="560px"></asp:Label>
        <br /><br />
    </div>
</asp:Content>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <title>Alta Mensaje</title>
</asp:Content>
