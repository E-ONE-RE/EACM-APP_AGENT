@EndUserText.label: 'Agent/Partner Registry'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity /EACM/C_Zprsc
  as projection on /EACM/I_Zprsc
{
  key MemberUuid,
      Zcdaz,
      Erdat,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:/EACM/CL_VE_MEMBER_FC'
      @EndUserText.label: 'Field Control'
      virtual MemberFieldControl : abap.int2,

      Zmena,
      Name1,
      Name2,
      Zdtna,
      Zluna,
      Land1,
      Bland,
      Zsess,
      Stcd1,
      Zppar,
      Zdtin,
      Zdtfi,
      Zstre,
      Zaucr,
      Zdtcr,
      Zorcr,
      Zcamd,
      Zdtmd,
      Zormd,
      CreatedBy,
      CreatedAt,
      ChangedBy,
      ChangedAt,
      LocalLastChangedAt,

      _Agent : redirected to parent /EACM/C_ZPRAA
}
