using System;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MessengerII;

public partial class BandejaDeSalida : System.Web.UI.Page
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

    private void CargarCategorias()
    {
        try
        {
            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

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
            string Emisor = (Session["Usuario"] as Usuario)?.NomUsu;
            if (string.IsNullOrWhiteSpace(Emisor))
            {
                lblError.Text = "No se encontró el usuario logueado en la sesión.";
                return;
            }

            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

            var lista = db.Mensajes
                          .Where(m => m.UsuarioEmisor != null && m.UsuarioEmisor.NomUsu == Emisor)
                          .OrderByDescending(m => m.FechaEnv)
                          .Select(m => new { m.NumeroInterno, m.FechaEnv, m.MenAsunto })
                          .ToList();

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
            string Emisor = (Session["Usuario"] as Usuario)?.NomUsu;
            if (string.IsNullOrWhiteSpace(Emisor))
            {
                lblError.Text = "No se encontró el usuario logueado en la sesión.";
                return;
            }

            int mes; bool filtraMes = int.TryParse((txtMes.Text ?? "").Trim(), out mes) && mes >= 1 && mes <= 12;
            int anio; bool filtraAnio = int.TryParse((txtAnio.Text ?? "").Trim(), out anio) && anio >= 1900 && anio <= 9999;

            string Recibe = (txtReceptor.Text ?? "").Trim();
            bool filtraRecibe = !string.IsNullOrWhiteSpace(Recibe);

            string codCat = ddlCategoria.SelectedValue;
            bool filtraCat = !string.IsNullOrEmpty(codCat);

            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;
            if (db == null) { lblError.Text = "No se encontró el contexto de base de datos."; return; }

            var consulta = db.Mensajes.Where(m => m.UsuarioEmisor != null && m.UsuarioEmisor.NomUsu == Emisor);

            if (filtraMes) consulta = consulta.Where(m => m.FechaEnv.Month == mes);
            if (filtraAnio) consulta = consulta.Where(m => m.FechaEnv.Year == anio);

            if (filtraRecibe)
                consulta = consulta.Where(m => m.UsuarioRecibe.Any(u => u.NomUsu == Recibe));

            if (filtraCat)
                consulta = consulta.Where(m => m.Categoria != null && m.Categoria.Codigo == codCat);

            var lista = consulta
                        .OrderByDescending(m => m.FechaEnv)
                        .Select(m => new { m.NumeroInterno, m.FechaEnv, m.MenAsunto })
                        .ToList();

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
            txtMes.Text = string.Empty;
            txtAnio.Text = string.Empty;
            txtReceptor.Text = string.Empty;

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

            int numero = Convert.ToInt32(gvMensajes.SelectedDataKey.Value);

            BDMessengerIIEntities db = Application["MiContexto"] as BDMessengerIIEntities;

            var detalle = db.Mensajes
                            .Where(x => x.NumeroInterno == numero)
                            .Select(x => new
                            {
                                x.NumeroInterno,
                                x.FechaEnv,
                                EmisorCod = x.UsuarioEmisor.NomUsu,
                                EmisorNom = x.UsuarioEmisor.NomCUsu,
                                EmisorMail = x.UsuarioEmisor.Mail,
                                CatNombre = x.Categoria.Nombre,
                                x.MenAsunto,
                                x.MenTexto,
                                x.FechaCad,
                                Receptores = x.UsuarioRecibe
                                             .Select(u => new { Cod = u.NomUsu, Nom = u.NomCUsu, Mail = u.Mail })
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
            lblCaduca.Text = detalle.FechaCad.ToString("yyyy-MM-dd");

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
