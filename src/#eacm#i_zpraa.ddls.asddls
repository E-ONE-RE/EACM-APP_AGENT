@EndUserText.label: 'Agent master'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity /EACM/I_ZPRAA
  as select from /eacm/zpraa

  composition [0..*] of /EACM/I_Zprsc as _Member
//
  composition [0..*] of /EACM/I_Zpras as _CompanyAssignment

  association [0..*] to /EACM/I_Zpr35 as _Mandate  on $projection.Zcdaz = _Mandate.Zcdaz

  association [0..*] to /EACM/I_ZPRCN as _Contract on $projection.Zcdaz = _Contract.Zcdaz

{
  key zcdaz                 as Zcdaz,
      erdat                 as Erdat,
      zalage                as Zalage,
      zccia                 as Zccia,
      ztrib                 as Ztrib,
      lifnr                 as Lifnr,
      zsena                 as Zsena,
      zsfir                 as Zsfir,
      zsfon                 as Zsfon,

      @Consumption.valueHelpDefinition: [{ entity: { name: '/EACM/I_Zpr02', element: 'Ztpag' }, useForValidation: true }]
      ztpag                 as Ztpag,

      @Consumption.valueHelpDefinition: [{ entity: { name: '/EACM/I_Zpr03', element: 'Ztsoc' }, useForValidation: true }]
      ztsoc                 as Ztsoc,

      znsoc                 as Znsoc,
      zstre                 as Zstre,
      name1                 as Name1,
      vkbur                 as Vkbur,
      vkgrp                 as Vkgrp,
      kunnr                 as Kunnr,
      name2                 as Name2,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_CurrencyStdVH', element: 'Currency' }, useForValidation: true }]
      zwage                 as Zwage,

      zcodpre               as Zcodpre,
      znoena                as Znoena,
      zcdtxt                as Zcdtxt,
      zmena                 as Zmena,
      zsubag                as Zsubag,
      bukrs                 as Bukrs,
      mailaddress           as Mailaddress,
      zcamd                 as Zcamd,
      tcode                 as Tcode,
      zdtmd                 as Zdtmd,
      bollo                 as Bollo,
      blart                 as Blart,
      ndblart               as Ndblart,
      study                 as Study,
      vkorg                 as Vkorg,

      @Consumption.valueHelpDefinition: [{ entity: { name: '/EACM/I_MD_WERKS', element: 'Zwerks' }, useForValidation: true }]
      zwerks                as Zwerks,

      case zstre
        when 'A' then 1
        when 'S' then 2
        else 3
      end                   as StatusCriticality,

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

      _Member,
      _CompanyAssignment,
      _Mandate,
      _Contract
}
