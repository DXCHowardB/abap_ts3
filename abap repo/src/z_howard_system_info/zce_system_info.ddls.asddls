@EndUserText.label: 'System Info - Custom Entity'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_SYSTEM_INFO_QUERY'
define custom entity ZCE_SYSTEM_INFO
{
      @UI.lineItem     : [{ position: 10, label: 'System ID' }]
      @UI.selectionField:[{ position: 10 }]
  key system_id        : sysysid;

      @UI.lineItem     : [{ position: 20, label: 'SAP Release' }]
      sap_release      : sysaprl;

      @UI.lineItem     : [{ position: 30, label: 'Host Name' }]
      host_name        : syhost;

      @UI.lineItem     : [{ position: 40, label: 'Full Qualified Host Name' }]
      fqhn             : abap.string;

      @UI.lineItem     : [{ position: 50, label: 'Database System' }]
      db_system        : sydbsys;

      @UI.lineItem     : [{ position: 60, label: 'Database Host' }]
      db_host          : rfcdbhost;

      @UI.lineItem     : [{ position: 70, label: 'Database Name' }]
      db_name          : sysysid;

      @UI.lineItem     : [{ position: 80, label: 'Operating System' }]
      operating_system : syopsys;

      @UI.lineItem     : [{ position: 90, label: 'Kernel Release' }]
      kernel_release   : sykernrl;

      @UI.lineItem     : [{ position: 100, label: 'IP Address (v4)' }]
      ip_address       : rfcipaddr;

      @UI.lineItem     : [{ position: 110, label: 'IP Address (v6)' }]
      ip_address_v6    : abap.char(255);

      @UI.lineItem     : [{ position: 120, label: 'RFC Destination' }]
      rfc_destination  : rfcdest;

      @UI.lineItem     : [{ position: 130, label: 'Is S/4HANA' }]
      is_s4hana        : abap_boolean;
}
