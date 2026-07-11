@EndUserText.label: 'Agent/company master'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity /EACM/C_Zpras
  as projection on /EACM/I_Zpras
{
  key   Zcdaz,
  key   Bukrs,
  key   Erdat,
        Ztman,
        Zdtin,
        Zdtfi,
        Zstre,
        CreatedBy,
        CreatedAt,
        ChangedBy,
        ChangedAt,
        LocalLastChangedAt,

        _Agent : redirected to parent /EACM/C_ZPRAA
}
