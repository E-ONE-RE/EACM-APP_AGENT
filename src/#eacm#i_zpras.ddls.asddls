@EndUserText.label: 'Agent/company master'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_Zpras
  as select from /eacm/zpras

  association to parent /EACM/I_ZPRAA as _Agent
    on $projection.Zcdaz = _Agent.Zcdaz
//    and $projection.Erdat = _Agent.Erdat

{
  key zcdaz as Zcdaz,
  key bukrs as Bukrs,
  key erdat as Erdat,
      ztman as Ztman,
      zdtin as Zdtin,
      zdtfi as Zdtfi,
      zstre as Zstre,

      @Semantics.user.createdBy: true
      created_by as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at as CreatedAt,

      @Semantics.user.lastChangedBy: true
      changed_by as ChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      changed_at as ChangedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _Agent
}
