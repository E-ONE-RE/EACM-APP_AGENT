@EndUserText.label: 'Fiscal Calculation Type Value Help'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Search.searchable: true

define view entity /EACM/I_ZFISCMTP_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
    p_domain_name: '/EACM/ZFISCMTP'
  ) as DomainValues
{
  @EndUserText.label: 'Calculation Type'
  @ObjectModel.text.element: ['Description']
  key DomainValues.value_low as Zfiscmtp,

  @EndUserText.label: 'Description'
  @Semantics.text: true
  DomainValues.text as Description
}
where DomainValues.language = $session.system_language
