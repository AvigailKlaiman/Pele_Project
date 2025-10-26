@isTest
global with sharing class ShovalUpdateDataMock  implements WebServiceMock{

    global void doInvoke(           
        Object stub,
        Object request,
        Map<String, Object> response,
        String endpoint,
        String soapAction,
        String requestName,
        String responseNS,
        String responseName,
        String responseType) {  
            
            Outbound_ShovalUpsertData_SOAP.DT_ChangeOfSupplierRequest_Resp response_x = new Outbound_ShovalUpsertData_SOAP.DT_ChangeOfSupplierRequest_Resp();
            
            Outbound_ShovalUpsertData_SOAP.Cases_element[] cases = new List<Outbound_ShovalUpsertData_SOAP.Cases_element>();
            Outbound_ShovalUpsertData_SOAP.Cases_element casesEl = new Outbound_ShovalUpsertData_SOAP.Cases_element();
            Outbound_ShovalUpsertData_SOAP.Mone_element mone = new Outbound_ShovalUpsertData_SOAP.Mone_element();
            Outbound_ShovalUpsertData_SOAP.Monim_element[] listMonim = new List<Outbound_ShovalUpsertData_SOAP.Monim_element>();                       
    
            Outbound_ShovalUpsertData_SOAP.Case_element cas = new Outbound_ShovalUpsertData_SOAP.Case_element();
			Outbound_ShovalUpsertData_SOAP.Monim_element monimEl = new Outbound_ShovalUpsertData_SOAP.Monim_element(); 

            mone.DeviceCategory = '';
            mone.DeviceSerial = '';
            mone.Status = '';
            mone.ErrorCode = 'IEC013'; 
            monimEl.Mone = mone;
			listMonim.add(monimEl);
            
            cas.Monim = listMonim;
            cas.RequestID = '5003M0000023';
            casesEl.Case_x = cas;
            cases.add(casesEl);
            response_x.Cases = cases;

            response.put('response_x', response_x);
        }
}