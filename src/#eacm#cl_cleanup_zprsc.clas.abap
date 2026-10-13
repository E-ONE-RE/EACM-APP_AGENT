CLASS /eacm/cl_cleanup_zprsc DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
protected section.
private section.
ENDCLASS.



CLASS /EACM/CL_CLEANUP_ZPRSC IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    cl_abap_lock_object_factory=>dequeue_all( _synchronous = abap_true ).
    out->write( 'All enqueue locks released.' ).
  ENDMETHOD.
ENDCLASS.
