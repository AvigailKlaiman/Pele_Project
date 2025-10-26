// Test: LCBaseControllerTest
public without sharing class LCBaseController {

    public class LCBaseControllerException extends Exception {}

    // params map: param name => param value
    @AuraEnabled
    public static LCResponse execute(String controllerName, Map<String, Object> params) {
        System.debug('controllerName: ' + controllerName);
        System.debug('params: ' + params);
        try {
            System.Type type = Type.forName(controllerName);
            if (type == null) {
                throw new LCBaseControllerException(controllerName + ' isn\'t a valid controller name.');
            }

            Object instance = type.newInstance();
            if (!(instance instanceof ILCController)) {
                throw new LCBaseControllerException(controllerName + ' isn\'t an instance of an interface.');
            }

            ILCController executer = (ILCController) instance;
            return executer.executeAction(params);
        } catch (Exception e) {
            System.debug('Error on line: ' + e.getLineNumber() + '\nMessage: ' + e.getMessage() + '\nStack Trace: ' + e.getStackTraceString());
            return new LCResponse(e);
        }
    }
}