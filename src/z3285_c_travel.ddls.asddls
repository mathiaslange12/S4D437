@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Flight Travel (Projection View)'

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

@Search.searchable: true

define root view entity Z3285_C_TRAVEL
  provider contract transactional_query
  as projection on Z3285_R_TRAVEL

{
  key AgencyId,
  key TravelId,

      @Search.defaultSearchElement: true
      Description,

      @Consumption.valueHelpDefinition: [ { entity: { name: '/DMO/I_Customer_StdVH', element: 'CustomerID' } } ]
      @Search.defaultSearchElement: true
      CustomerId,

      BeginDate,
      EndDate,
      @EndUserText.label: 'Duration (Days)'
      Duration,
      Status,
      ChangedAt,
      ChangedBy,
      LocChangedAt,

      _TravelItem : redirected to composition child Z3285_C_TRAVELITEM
}
