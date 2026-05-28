@AbapCatalog.extensibility: { extensible: true,
                              allowNewDatasources: false,
                              dataSources: [ 'Item' ], 
                              elementSuffix: 'ZML'
                              }

@AbapCatalog.viewEnhancementCategory: [ #PROJECTION_LIST ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Extension Include for Travel Items'

@Metadata.ignorePropagatedAnnotations: true

define view entity Z3285_E_TravelItem
  as select from z3285_tritem as Item

{
  key item_uuid as ItemUUID
}
