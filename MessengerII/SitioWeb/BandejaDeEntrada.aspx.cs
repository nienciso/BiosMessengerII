using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;

public partial class BandejaDeEntrada : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            try
            {
                BDMessengerIIEntities db = (BDMessengerIIEntities)Application["MiContexto"];

                CargarCategorias();
                CargarGrilla();
                pnlDetalle.Visible = false;
                lblError.Text = string.Empty;
            }
            catch (Exception ex)
            {
                lblError.Text = "Error al cargar la página: " + ex.Message;
            }
        }
    }

    private List<object> ObtenerMensajes(string session, DateTime? fechaFiltro, string Filtro, string codigoCat)
    {
        BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

        DateTime ahora = DateTime.Now;

        List<Mensajes> Lista = db.Mensajes
            .Where(m => m.UsuarioRecibe.Any(u => u.NomUsu == session) && m.FechaCad > ahora)
            .ToList();

        if (fechaFiltro.HasValue)
        {
            DateTime f = fechaFiltro.Value.Date;
            Lista = Lista.Where(m => m.FechaEnv.Date == f).ToList();
        }

        if (!string.IsNullOrWhiteSpace(Filtro))
        {
            string r = Filtro.Trim();
            Lista = Lista
                .Where(m => m.UsuarioEmisor != null &&
                            (m.UsuarioEmisor.NomUsu == r ||
                             ((m.UsuarioEmisor.NomCUsu ?? string.Empty).Contains(r))))
                .ToList();
        }

        if (!string.IsNullOrEmpty(codigoCat))
        {
            Lista = Lista
                .Where(m => m.Categoria != null && m.Categoria.Codigo == codigoCat)
                .ToList();
        }

        List<object> lista = Lista
            .OrderByDescending(m => m.FechaEnv)
            .Select(m => (object)new
            {
                NumeroInterno = m.NumeroInterno,
                Fecha = m.FechaEnv,
                Asunto = m.MenAsunto,
                Remitente = m.UsuarioEmisor != null ? m.UsuarioEmisor.NomUsu : "(desconocido)"
            })
            .ToList();

        return lista;
    }

    private void CargarCategorias()
    {
        try
        {
            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;
            if (db == null) { lblError.Text = "No se encontró el contexto de base de datos."; return; }

            ddlCategoria.DataSource = db.Categoria
                                        .OrderBy(c => c.Nombre)
                                        .Select(c => new { c.Codigo, c.Nombre })
                                        .ToList();
            ddlCategoria.DataTextField = "Nombre";
            ddlCategoria.DataValueField = "Codigo";
            ddlCategoria.DataBind();
            ddlCategoria.Items.Insert(0, new ListItem("-- Todas --", ""));
        }
        catch (Exception ex)
        {
            lblError.Text = "No se pudieron cargar las categorías: " + ex.Message;
        }
    }

    private void CargarGrilla()
    {
        try
        {
            string session = (Session["Usuario"] as Usuario)?.NomUsu;
            if (string.IsNullOrWhiteSpace(session))
            {
                lblError.Text = "No se encontró el usuario logueado en la sesión.";
                return;
            }

            List<object> lista = ObtenerMensajes(session, null, null, null);

            gvMensajes.DataSource = lista;
            gvMensajes.DataBind();
            lblError.Text = string.Empty;
        }
        catch (Exception ex)
        {
            lblError.Text = "Error al cargar los mensajes: " + ex.Message;
        }
    }

    protected void btnBuscar_Click(object sender, EventArgs e)
    {
        try
        {
            string session = (Session["Usuario"] as Usuario)?.NomUsu;
            if (string.IsNullOrWhiteSpace(session))
            {
                lblError.Text = "No se encontró el usuario logueado en la sesión.";
                return;
            }

            string textoFecha = (txtFecha.Text ?? "").Trim();

            DateTime fechaFiltro;
            bool Fecha = DateTime.TryParse(textoFecha, out fechaFiltro);

            if (textoFecha != "" && !Fecha)
            {
                lblError.Text = "La fecha no es válida. Ejemplo: 2025-10-29";
                return;
            }

            string remitente = (txtRemitente.Text ?? string.Empty).Trim();
            string codigoCategoria = ddlCategoria.SelectedValue;

            List<object> lista = ObtenerMensajes(
                session,
                Fecha ? (DateTime?)fechaFiltro : null,
                remitente,
                codigoCategoria
            );

            gvMensajes.SelectedIndex = -1;
            pnlDetalle.Visible = false;
            gvMensajes.DataSource = lista;
            gvMensajes.DataBind();
            lblError.Text = string.Empty;
        }
        catch (Exception ex)
        {
            lblError.Text = "Error al aplicar filtros: " + ex.Message;
        }
    }

    protected void btnLimpiar_Click(object sender, EventArgs e)
    {
        try
        {
            txtFecha.Text = string.Empty;
            txtRemitente.Text = string.Empty;
            ddlCategoria.ClearSelection();
            if (ddlCategoria.Items.Count > 0) ddlCategoria.SelectedIndex = 0;

            gvMensajes.SelectedIndex = -1;
            pnlDetalle.Visible = false;

            CargarGrilla();
            lblError.Text = string.Empty;
        }
        catch (Exception ex)
        {
            lblError.Text = "Error al limpiar filtros: " + ex.Message;
        }
    }

    protected void gvMensajes_SelectedIndexChanged(object sender, EventArgs e)
    {
        try
        {
            if (gvMensajes.SelectedDataKey == null)
            {
                pnlDetalle.Visible = false;
                return;
            }

            int numeroInterno = Convert.ToInt32(gvMensajes.SelectedDataKey.Value);

            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;
            if (db == null) { lblError.Text = "No se encontró el contexto de base de datos."; return; }

            var detalle = db.Mensajes
                .Where(m => m.NumeroInterno == numeroInterno)
                .Select(m => new
                {
                    m.NumeroInterno,
                    m.FechaEnv,
                    EmisorCod = m.UsuarioEmisor.NomUsu,
                    EmisorNom = m.UsuarioEmisor.NomCUsu,
                    EmisorMail = m.UsuarioEmisor.Mail,
                    CatNombre = m.Categoria.Nombre,
                    m.MenAsunto,
                    m.MenTexto,
                    m.FechaCad,
                    Receptores = m.UsuarioRecibe.Select(u => new { Cod = u.NomUsu, Nom = u.NomCUsu, Mail = u.Mail })
                })
                .FirstOrDefault();

            if (detalle == null)
            {
                pnlDetalle.Visible = false;
                lblError.Text = "No se encontró el mensaje seleccionado.";
                return;
            }

            lblNum.Text = detalle.NumeroInterno.ToString();
            lblFechaEnv.Text = detalle.FechaEnv.ToString("yyyy-MM-dd HH:mm");
            lblEmisor.Text = detalle.EmisorNom + " (" + detalle.EmisorCod + ") - " + detalle.EmisorMail;
            lblCategoria.Text = detalle.CatNombre;
            lblAsunto.Text = detalle.MenAsunto;
            lblTexto.Text = detalle.MenTexto;
            lblCaduca.Text = detalle.FechaCad > DateTime.Now
                ? detalle.FechaCad.ToString("yyyy-MM-dd")
                : "(sin vencimiento)";

            gvDestinatarios.DataSource = detalle.Receptores.ToList();
            gvDestinatarios.DataBind();

            pnlDetalle.Visible = true;
            lblError.Text = string.Empty;
        }
        catch (Exception ex)
        {
            pnlDetalle.Visible = false;
            lblError.Text = "Error al mostrar el detalle: " + ex.Message;
        }
    }
}
