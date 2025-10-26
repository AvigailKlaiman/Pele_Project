@isTest
private class CSVMappingServiceTest {

    @isTest
    static void getCSVMapping_Test() {
        Test.startTest();
        CSVMappingService.getInstance('mobility').getCSVMapping();
        Test.stopTest();
    }

    @isTest
    static void getFieldNamesMap_Test() {
        Test.startTest();
        CSVMappingService.getInstance('mobility').getFieldNamesMap();
        Test.stopTest();
    }
}