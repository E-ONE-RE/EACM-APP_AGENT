@EndUserText.label: 'Agent data for Enasarco'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/C_Zpr35
  provider contract transactional_query
  as projection on /EACM/I_Zpr35
{
  key Bukrs,
  key Zcdaz,
      _Agente.Name1,
      Zdtfr,
      Zmena,
      Zdtin,
      CreatedBy,
      CreatedAt,
      ChangedBy,
      ChangedAt,
      LocalLastChangedAt
}
