@EndUserText.label: 'Agent master'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity /EACM/C_ZPRAA
  provider contract transactional_query
  as projection on /EACM/I_ZPRAA
{
  key Zcdaz,
      Erdat,
      Zalage,
      Zccia,
      Ztrib,
      Lifnr,
      Zsena,
      Zsfir,
      Zsfon,
      Ztpag,
      Ztsoc,
      Znsoc,
      Zstre,
      Name1,
      Vkbur,
      Vkgrp,
      Kunnr,
      Name2,
      Zwage,
      Zcodpre,
      Znoena,
      Zcdtxt,
      Zmena,
      Zsubag,
      Bukrs,
      Mailaddress,
      Zcamd,
      Tcode,
      Zdtmd,
      Bollo,
      Blart,
      Ndblart,
      Study,
      Vkorg,
      Zwerks,
      StatusCriticality,
      CreatedBy,
      CreatedAt,
      ChangedBy,
      ChangedAt,
      LocalLastChangedAt,

      _Member            : redirected to composition child /EACM/C_Zprsc,
      _CompanyAssignment : redirected to composition child /EACM/C_Zpras,
      _Mandate           : redirected to /EACM/C_Zpr35,
      _Contract          : redirected to /EACM/C_ZPRCN
}
