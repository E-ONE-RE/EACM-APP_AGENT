@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: '/eacm/prcn'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity /EACM/I_ZPRCN
  as select from /eacm/prcn  as zprcn

  association [0..1] to /EACM/I_ZPRAA as _Agente
    on $projection.Zcdaz = _Agente.Zcdaz
    
{
  key zcdaz                 as Zcdaz,
  key bukrs                 as Bukrs,
  key zcdco                 as Zcdco,
      ztman                 as Ztman,
      zdtin                 as Zdtin,
      zdtfi                 as Zdtfi,
      ztprv                 as Ztprv,
      zsca1                 as Zsca1,
      zpan1                 as Zpan1,
      zsca2                 as Zsca2,
      zpan2                 as Zpan2,
      zsca3                 as Zsca3,
      zpan3                 as Zpan3,
      zsca4                 as Zsca4,
      zpan4                 as Zpan4,
      zsind                 as Zsind,
      zaasc                 as Zaasc,
      zapnc                 as Zapnc,
      zstre                 as Zstre,
      zsubt                 as Zsubt,
      zsubt2                as Zsubt2,
      zaucr                 as Zaucr,
      zdtcr                 as Zdtcr,
      zorcr                 as Zorcr,
      zcamd                 as Zcamd,
      zdtmd                 as Zdtmd,
      zormd                 as Zormd,
      zprsc                 as Zprsc,
      zpan5                 as Zpan5,
      znonc                 as Znonc,
      zclpr1                as Zclpr1,
      @Semantics.amount.currencyCode: 'Waers'
      zimpf1                as Zimpf1,
      zclpr2                as Zclpr2,
      @Semantics.amount.currencyCode: 'Waers'
      zimpf2                as Zimpf2,
      vkorg                 as Vkorg,
      vtweg                 as Vtweg,
      ztclose               as Ztclose,
      zdatamin              as Zdatamin,
      zclpr_cf              as ZclprCf,
      zmescong              as Zmescong,
      zdtconf               as Zdtconf,
      @Semantics.amount.currencyCode: 'Waers'
      zmingar               as Zmingar,
      @Semantics.amount.currencyCode: 'Waers'
      zmasgar               as Zmasgar,
      zdurmes               as Zdurmes,
      zclpr_m               as ZclprM,
      zggest                as Zggest,
      erdat                 as Erdat,
      znfxa                 as Znfxa,
      ztprv2                as Ztprv2,
      ztprv_pec             as ZtprvPec,
      ztprv_pec2            as ZtprvPec2,
      ztprv_mm2             as ZtprvMm2,
      zfiscmtp              as Zfiscmtp,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      waers                 as Waers,
      zfiscmdt              as Zfiscmdt,
      zdtif1                as Zdtif1,
      zdtff1                as Zdtff1,
      zdtif2                as Zdtif2,
      zdtff2                as Zdtff2,
      mwskz                 as Mwskz,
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
