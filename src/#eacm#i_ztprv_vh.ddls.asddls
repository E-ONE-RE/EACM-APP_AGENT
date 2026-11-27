@EndUserText.label: 'Commission Type Value Help'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Search.searchable: true

define view entity /EACM/I_ZTPRV_VH
  as select from /eacm/ztcpr06
{
  @EndUserText.label: 'Commission Type Code'
  @Search.defaultSearchElement: true
  @UI.lineItem: [{ position: 10 }]
  key ztprv as Ztprv,

  @EndUserText.label: 'Description'
  @Search.defaultSearchElement: true
  @UI.lineItem: [{ position: 20 }]
  zdesp as Description,

  @EndUserText.label: 'Additional Description'
  @UI.lineItem: [{ position: 30 }]
  zde2p as AdditionalDescription
}
