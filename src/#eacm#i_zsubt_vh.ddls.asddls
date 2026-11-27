@EndUserText.label: 'Commission Calculation Value Help'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Search.searchable: true

define view entity /EACM/I_ZSUBT_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE(
                   p_domain_name: '/EACM/ZSUBT'
                 ) as Values

    left outer join DDCDS_CUSTOMER_DOMAIN_VALUE_T(
                      p_domain_name: '/EACM/ZSUBT'
                    ) as Texts
      on  Texts.domain_name    = Values.domain_name
      and Texts.value_position = Values.value_position
      and Texts.language       = $session.system_language

{
  @EndUserText.label: 'Comm. calc.'
  @Search.defaultSearchElement: true
  @ObjectModel.text.element: ['Description']
  key Values.value_low as Zsubt,

  @EndUserText.label: 'Description'
  @Search.defaultSearchElement: true
  Texts.text as Description
}
