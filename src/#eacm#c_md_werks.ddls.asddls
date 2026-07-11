@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: '/EACM/MD_WERKS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity /EACM/C_MD_WERKS
  provider contract TRANSACTIONAL_QUERY
  as projection on /EACM/I_MD_WERKS
  association [1..1] to /EACM/I_MD_WERKS as _BaseEntity on $projection.ZWERKS = _BaseEntity.ZWERKS
{
  key Zwerks,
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
