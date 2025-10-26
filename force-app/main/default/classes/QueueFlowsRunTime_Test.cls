@isTest
public with sharing class QueueFlowsRunTime_Test {

    @TestSetup
    static void Setup(){
    }

    @isTest
    public static void QueueFlowsRunTimeTest() {
        Test.startTest();
		String jobID = System.schedule('NameForTest', '0 0 14 * * ?', new QueueFlowsRunTime_Sched());
        Test.stopTest();
    }
}