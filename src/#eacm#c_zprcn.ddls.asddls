@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Agent Contract'
}
@ObjectModel: {
  sapObjectNodeType.name: '/eacm/prcn'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity /EACM/C_ZPRCN
  provider contract transactional_query
  as projection on /EACM/I_ZPRCN
  association [1..1] to /EACM/I_ZPRCN as _BaseEntity on $projection.Zcdaz = _BaseEntity.Zcdaz and $projection.Bukrs = _BaseEntity.Bukrs and $projection.Zcdco = _BaseEntity.Zcdco
{
  @Consumption.valueHelpDefinition: [ {
    entity.name: '/EACM/I_ZPRAA',
    entity.element: 'Zcdaz',
    useForValidation: true
  } ]
  key Zcdaz,
  key Bukrs,
  key Zcdco,
  Ztman,
  Zdtin,
  Zdtfi,
  Ztprv,
  Zsca1,
  Zpan1,
  Zsca2,
  Zpan2,
  Zsca3,
  Zpan3,
  Zsca4,
  Zpan4,
  Zsind,
  Zaasc,
  Zapnc,
  Zstre,
  Zsubt,
  Zsubt2,
  Zaucr,
  Zdtcr,
  Zorcr,
  Zcamd,
  Zdtmd,
  Zormd,
  Zprsc,
  Zpan5,
  Znonc,
  Zclpr1,
  @Semantics: {
    amount.currencyCode: 'Waers'
  }
  Zimpf1,
  Zclpr2,
  @Semantics: {
    amount.currencyCode: 'Waers'
  }
  Zimpf2,
  Vkorg,
  Vtweg,
  Ztclose,
  Zdatamin,
  ZclprCf,
  Zmescong,
  Zdtconf,
  @Semantics: {
    amount.currencyCode: 'Waers'
  }
  Zmingar,
  @Semantics: {
    amount.currencyCode: 'Waers'
  }
  Zmasgar,
  Zdurmes,
  ZclprM,
  Zggest,
  Erdat,
  Znfxa,
  Ztprv2,
  ZtprvPec,
  ZtprvPec2,
  ZtprvMm2,
  Zfiscmtp,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'Currency',
      entity.name: 'I_CurrencyStdVH',
      useForValidation: true
    } ]
  }
  Waers,
  Zfiscmdt,
  Zdtif1,
  Zdtff1,
  Zdtif2,
  Zdtff2,
  Mwskz,
  _Agente.Name1 as Name1,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.lastChangedBy: true
  }
  ChangedBy,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  ChangedAt,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
