@isTest
global class RequestPerMeterCheckMock implements WebServiceMock{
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
            Outbound_ManamMeterValidation.ReturnCode resRetCode = new Outbound_ManamMeterValidation.ReturnCode();
            resRetCode.Rc = '0';
            resRetCode.RcText = 'OK';
            resRetCode.RequestNumber = '123456789321';

            Outbound_ManamRequestMeter.SendMeterListResponse_element response_x = new Outbound_ManamRequestMeter.SendMeterListResponse_element();
            response_x.SendMeterListResult = resRetCode;
            response.put('response_x', response_x);
        }
}