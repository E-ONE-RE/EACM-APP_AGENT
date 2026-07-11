@EndUserText.label: 'Member master'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity /EACM/I_Zprsc
  as select from /eacm/zprsc

  association to parent /EACM/I_ZPRAA as _Agent
    on $projection.Zcdaz = _Agent.Zcdaz
//    and $projection.Erdat = _Agent.Erdat

{
  key member_uuid as MemberUuid,
      zcdaz as Zcdaz,
      erdat as Erdat,
      zmena as Zmena,
      name1 as Name1,
      name2 as Name2,
      zdtna as Zdtna,
      zluna as Zluna,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_CountryVH', element: 'Country' } }]
      land1 as Land1,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_RegionVH', element: 'Region' },
        additionalBinding: [{ localElement: 'Land1', element: 'Country', usage: #FILTER }] }]
      bland as Bland,

      zsess as Zsess,
      stcd1 as Stcd1,
      zppar as Zppar,
      zdtin as Zdtin,
      zdtfi as Zdtfi,
      zstre as Zstre,
      zaucr as Zaucr,
      zdtcr as Zdtcr,
      zorcr as Zorcr,
      zcamd as Zcamd,
      zdtmd as Zdtmd,
      zormd as Zormd,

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
