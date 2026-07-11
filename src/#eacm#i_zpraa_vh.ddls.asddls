@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help agent'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/I_ZPRAA_VH
  as select from /eacm/zpraa
{
  key zcdaz as Zcdaz,
  key erdat as Erdat,
      name1 as Name1
}
where
  zstre = ''
