@EndUserText.label: 'Agent data for Enasarco'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity /EACM/I_Zpr35
  as select from /eacm/zpr35

  association [0..1] to /EACM/I_ZPRAA as _Agente on $projection.Zcdaz = _Agente.Zcdaz

{
  key bukrs                 as Bukrs,
  key zcdaz                 as Zcdaz,
      zdtfr                 as Zdtfr,
      zmena                 as Zmena,
      zdtin                 as Zdtin,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,

      @Semantics.user.lastChangedBy: true
      changed_by            as ChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      changed_at            as ChangedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      _Agente
}
