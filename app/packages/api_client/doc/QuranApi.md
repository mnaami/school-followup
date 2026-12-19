# api_client.api.QuranApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getQuranStructure**](QuranApi.md#getquranstructure) | **GET** /api/v1/quran/{riwaya}/structure | Quran structure (surahs and division starts) for a riwaya


# **getQuranStructure**
> QuranStructureDto getQuranStructure(riwaya)

Quran structure (surahs and division starts) for a riwaya

### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getQuranApi();
final String riwaya = riwaya_example; // String | 

try {
    final response = api.getQuranStructure(riwaya);
    print(response);
} catch on DioException (e) {
    print('Exception when calling QuranApi->getQuranStructure: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **riwaya** | **String**|  | 

### Return type

[**QuranStructureDto**](QuranStructureDto.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

