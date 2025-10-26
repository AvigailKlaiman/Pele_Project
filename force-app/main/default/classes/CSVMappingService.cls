public without sharing class CSVMappingService {

    private static CSVMappingService instance;

    private List<CSVMapping__mdt> records;
    private Map<String, String> checkboxsMap = new Map<String, String>{
        'mobility' => 'IsMobility__c',
        'information' => 'IsInformation__c',
        'endDeal' => 'IsEndDeal__c'
    };

    private CSVMappingService(String requestType) {
        this.obtainRecords(checkboxsMap.get(requestType));
    }

    public static CSVMappingService getInstance(String requestType) {
        if (instance == null) {
            instance = new CSVMappingService(requestType);
        }
        return instance;
    }

    private void obtainRecords(String checkbox) {
        this.records = Database.query(
            'SELECT Id'
               + ', DeveloperName'
               + ', FieldName__c'
               + ', ObjectAPIName__c'
               + ', FieldAPIName__c'
               + ', WithoutCharacters__c'
               + ', WithoutSpaces__c'
           + ' FROM CSVMapping__mdt'
          + ' WHERE ' + checkbox + ' = true');
    }

    public Map<String, CSVMapping__mdt> getCSVMapping() {
        Map<String, CSVMapping__mdt> csvMapping = new Map<String, CSVMapping__mdt>();

        for (CSVMapping__mdt record_i : this.records) {
            csvMapping.put(record_i.FieldName__c, record_i);
        }

        return csvMapping;
    }

    public Map<String, Map<String, String>> getFieldNamesMap() {
        Map<String, Map<String, String>> fieldNamesMap = new Map<String, Map<String, String>>();

        for (CSVMapping__mdt record_i : this.records) {
            if (!fieldNamesMap.containsKey(record_i.ObjectAPIName__c)) {
                fieldNamesMap.put(record_i.ObjectAPIName__c, new Map<String, String>());
            }
            fieldNamesMap.get(record_i.ObjectAPIName__c).put(record_i.FieldAPIName__c, record_i.FieldName__c);
        }

        return fieldNamesMap;
    }
}