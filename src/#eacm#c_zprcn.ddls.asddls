@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Agent Contract'
}
@Objectmodel: {
  Sapobjectnodetype.Name: '/eacm/prcn'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity /EACM/C_ZPRCN
  provider contract TRANSACTIONAL_QUERY
  as projection on /EACM/I_ZPRCN
  association [1..1] to /EACM/I_ZPRCN as _BaseEntity on $projection.ZCDAZ = _BaseEntity.ZCDAZ and $projection.BUKRS = _BaseEntity.BUKRS and $projection.ZCDCO = _BaseEntity.ZCDCO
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
    Amount.Currencycode: 'Waers'
  }
  Zimpf1,
  Zclpr2,
  @Semantics: {
    Amount.Currencycode: 'Waers'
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
    Amount.Currencycode: 'Waers'
  }
  Zmingar,
  @Semantics: {
    Amount.Currencycode: 'Waers'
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
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency',
      Entity.Name: 'I_CurrencyStdVH',
      Useforvalidation: true
    } ]
  }
  Waers,
  Zfiscmdt,
  Zdtif1,
  Zdtff1,
  Zdtif2,
  Zdtff2,
  Mwskz,
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Semantics: {
    User.Lastchangedby: true
  }
  ChangedBy,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  ChangedAt,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
