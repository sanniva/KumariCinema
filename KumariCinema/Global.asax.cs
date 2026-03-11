using System;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.UI;

namespace KumariCinema
{
    public class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            // Fix: Disable Unobtrusive Validation (requires jQuery mapping otherwise)
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;

            // Code that runs on application startup
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
        }
    }
}