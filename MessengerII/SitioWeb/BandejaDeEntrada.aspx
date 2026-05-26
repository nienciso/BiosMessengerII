<%@ Page Language="C#" AutoEventWireup="true" MasterPageFile="~/MP.master"
    CodeFile="BandejaDeEntrada.aspx.cs" Inherits="BandejaDeEntrada" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h2>Bandeja de Entrada</h2>

    <asp:Label ID="lblFecha" runat="server" Text="Fecha de recepción (yyyy-MM-dd):" AssociatedControlID="txtFecha"></asp:Label>
    <asp:TextBox ID="txtFecha" runat="server" Width="120px"></asp:TextBox>
    <br />

    <asp:Label ID="lblRemitente" runat="server" Text="Usuario Remitente:" AssociatedControlID="txtRemitente"></asp:Label>
    <asp:TextBox ID="txtRemitente" runat="server" Width="200px"></asp:TextBox>
    <br />

    <asp:Label ID="lblCategoriaFiltro" runat="server" Text="Categoría:" AssociatedControlID="ddlCategoria"></asp:Label>
    <asp:DropDownList ID="ddlCategoria" runat="server" Width="200px"></asp:DropDownList>
    <br /><br />

    <asp:Button ID="btnBuscar" runat="server" Text="Buscar" OnClick="btnBuscar_Click" />
    <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" OnClick="btnLimpiar_Click" />
    <br /><br />

    <asp:GridView ID="gvMensajes" runat="server"
                  AutoGenerateColumns="True"
                  AutoGenerateSelectButton="True"
                  DataKeyNames="NumeroInterno"
                  OnSelectedIndexChanged="gvMensajes_SelectedIndexChanged">
    </asp:GridView>
    <br />

    <asp:Panel ID="pnlDetalle" runat="server" Visible="False">
        <asp:Label ID="lblTituloDetalle" runat="server" Text="Detalle del mensaje" Font-Bold="True"></asp:Label>
        <br /><br />

        <asp:Label ID="lblNumTitulo" runat="server" Text="Número: "></asp:Label>
        <asp:Label ID="lblNum" runat="server"></asp:Label>
        <br />

        <asp:Label ID="lblFechaEnvTitulo" runat="server" Text="Fecha envío: "></asp:Label>
        <asp:Label ID="lblFechaEnv" runat="server"></asp:Label>
        <br />

        <asp:Label ID="lblEmisorTitulo" runat="server" Text="Emisor: "></asp:Label>
        <asp:Label ID="lblEmisor" runat="server"></asp:Label>
        <br />

        <asp:Label ID="lblCategoriaTitulo" runat="server" Text="Categoría: "></asp:Label>
        <asp:Label ID="lblCategoria" runat="server"></asp:Label>
        <br />

        <asp:Label ID="lblAsuntoTitulo" runat="server" Text="Asunto: "></asp:Label>
        <asp:Label ID="lblAsunto" runat="server"></asp:Label>
        <br />

        <asp:Label ID="lblTextoTitulo" runat="server" Text="Texto: "></asp:Label>
        <asp:Label ID="lblTexto" runat="server"></asp:Label>
        <br />

        <asp:Label ID="lblCaducaTitulo" runat="server" Text="Vence: "></asp:Label>
        <asp:Label ID="lblCaduca" runat="server"></asp:Label>
        <br /><br />

        <asp:Label ID="lblDestinatariosTitulo" runat="server" Text="Destinatarios:" Font-Bold="True"></asp:Label>
        <br />
        <asp:GridView ID="gvDestinatarios" runat="server" AutoGenerateColumns="True"></asp:GridView>
    </asp:Panel>

    <br />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>

</asp:Content>
