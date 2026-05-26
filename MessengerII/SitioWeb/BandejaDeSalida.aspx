<%@ Page Language="C#" AutoEventWireup="true"
    MasterPageFile="~/MP.master"
    CodeFile="BandejaDeSalida.aspx.cs"
    Inherits="BandejaDeSalida" %>

<asp:Content ID="Main" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <h2>Bandeja de Salida</h2>

    <asp:Label ID="lblMes" runat="server" Text="Mes (1-12):"></asp:Label>
    <asp:TextBox ID="txtMes" runat="server" Width="60" />
    <br />

    <asp:Label ID="lblAnio" runat="server" Text="Año (yyyy):"></asp:Label>
    <asp:TextBox ID="txtAnio" runat="server" Width="80" />
    <br />

    <asp:Label ID="lblReceptor" runat="server" Text="Usuario Receptor:"></asp:Label>
    <asp:TextBox ID="txtReceptor" runat="server" Width="160" />
    <br />

    <asp:Label ID="lblCategoriaFiltro" runat="server" Text="Categoría:" AssociatedControlID="ddlCategoria"></asp:Label>
    <asp:DropDownList ID="ddlCategoria" runat="server" Width="180" />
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
        <asp:Label ID="lblDetalleTitulo" runat="server" Text="Detalle del Mensaje" Font-Bold="True"></asp:Label>
        <br /><br />

        <asp:Label ID="lblNumT" runat="server" Text="Número: "></asp:Label>
        <asp:Label ID="lblNum" runat="server" />
        <br />

        <asp:Label ID="lblFechaEnvT" runat="server" Text="Fecha envío: "></asp:Label>
        <asp:Label ID="lblFechaEnv" runat="server" />
        <br />

        <asp:Label ID="lblEmisorT" runat="server" Text="Emisor: "></asp:Label>
        <asp:Label ID="lblEmisor" runat="server" />
        <br />

        <asp:Label ID="lblCategoriaT" runat="server" Text="Categoría: "></asp:Label>
        <asp:Label ID="lblCategoria" runat="server" />
        <br />

        <asp:Label ID="lblAsuntoT" runat="server" Text="Asunto: "></asp:Label>
        <asp:Label ID="lblAsunto" runat="server" />
        <br />

        <asp:Label ID="lblTextoT" runat="server" Text="Texto: "></asp:Label>
        <asp:Label ID="lblTexto" runat="server" />
        <br />

        <asp:Label ID="lblCaducaT" runat="server" Text="Vence: "></asp:Label>
        <asp:Label ID="lblCaduca" runat="server" />
        <br /><br />

        <asp:Label ID="lblDestT" runat="server" Text="Destinatarios:" Font-Bold="True"></asp:Label>
        <br />
        <asp:GridView ID="gvDestinatarios" runat="server" AutoGenerateColumns="True" />
    </asp:Panel>

    <br />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>

</asp:Content>
