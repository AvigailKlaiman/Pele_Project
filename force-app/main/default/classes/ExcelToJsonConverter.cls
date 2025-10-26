public class ExcelToJsonConverter {

    public static String convertExcelToJson(Id contentVersionId) {
        try {
            // Retrieve the ContentVersion record
            ContentVersion contentVersion = [SELECT VersionData FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];

            // Convert the ContentVersion data to a String
            Blob excelContentBlob = contentVersion.VersionData;
            String utf8Content = EncodingUtil.base64Encode(excelContentBlob);
           // String excelContent  = contentVersion.VersionData.toString();
            System.debug('***utf8Content  => '+utf8Content );
           // String utf8Content = EncodingUtil.base64Decode(excelContent).toString();

            // Convert CSV content to a list of maps
            List<Map<String, String>> csvData = csvToMaps(utf8Content);

            // Convert the list of maps to a JSON string
            String jsonString = JSON.serialize(csvData);

            // Use the JSON data as needed
            System.debug(jsonString);

            return jsonString;
        } catch (Exception e) {
            // Handle exceptions here
            System.debug('Error: ' + e.getMessage());
            return null;
        }
    }

    private static List<Map<String, String>> csvToMaps(String csvContent) {
        List<Map<String, String>> records = new List<Map<String, String>>();
        String[] lines = csvContent.split('\n');

        // Assuming the first line contains headers
        String[] headers = lines[0].split(',');

        for (Integer i = 1; i < lines.size(); i++) {
            String[] fields = lines[i].split(',');
            Map<String, String> record = new Map<String, String>();

            for (Integer j = 0; j < headers.size() && j < fields.size(); j++) {
                record.put(headers[j].trim(), fields[j].trim());
            }

            records.add(record);
        }

        return records;
    }
}