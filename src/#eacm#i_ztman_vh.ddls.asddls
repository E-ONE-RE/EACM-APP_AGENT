@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mandate Type Value Help'
@Search.searchable: true

define view entity /EACM/I_ZTMAN_VH
  as select from /eacm/zpr04
{
  @ObjectModel.text.element: ['Zdesm']
  @Search.defaultSearchElement: true
  key ztman as Ztman,

  @Semantics.text: true
  @Search.defaultSearchElement: true
  zdesm as Zdesm,

  zmesc as Zmesc
}
