@AbapCatalog.sqlViewName: 'ZCDSUX403CH00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 add chart in object page'
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_CHART_00
  as select from SEPM_I_Product
  association [*] to ZCDS_UX403_CHART_D_00 as _Sales
    on $projection.Product = _Sales.Product
{
  key Product,

      // add Main Category and Category here (see note)

      ProductType,

      _Sales
}
