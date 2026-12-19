# api_client.api.MembersApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**listMembers**](MembersApi.md#listmembers) | **GET** /api/v1/institutions/{iid}/members | 
[**updateMember**](MembersApi.md#updatemember) | **PUT** /api/v1/institutions/{iid}/members/{membershipId} | 


# **listMembers**
> BuiltList<MemberResponse> listMembers(iid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMembersApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listMembers(iid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling MembersApi->listMembers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 

### Return type

[**BuiltList&lt;MemberResponse&gt;**](MemberResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateMember**
> MemberResponse updateMember(iid, membershipId, memberUpdateRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getMembersApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String membershipId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MemberUpdateRequest memberUpdateRequest = ; // MemberUpdateRequest | 

try {
    final response = api.updateMember(iid, membershipId, memberUpdateRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling MembersApi->updateMember: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **membershipId** | **String**|  | 
 **memberUpdateRequest** | [**MemberUpdateRequest**](MemberUpdateRequest.md)|  | 

### Return type

[**MemberResponse**](MemberResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

