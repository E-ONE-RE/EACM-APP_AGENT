@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Commission Classification Value Help'
@Search.searchable: true

define view entity /EACM/I_ZCLPR_VH
  as select from /eacm/zpr08
{
  @EndUserText.label: 'Company Code'
  key bukrs as Bukrs,

  @EndUserText.label: 'Commission Classification'
  @Search.defaultSearchElement: true
  @ObjectModel.text.element: ['Zdesc']
  key zclpr as Zclpr,

  @EndUserText.label: 'Description'
  @Search.defaultSearchElement: true
  @Semantics.text: true
  zdesc as Zdesc
}
