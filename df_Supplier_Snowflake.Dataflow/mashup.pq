[DefaultOutputDestinationSettings = [DestinationDefinition = [Kind = "Reference", QueryName = "DefaultDestination", IsNewTarget = true], UpdateMethod = [Kind = "Replace"], DestinationTypeSettings = [Kind = "Table"]], StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared SupplierCategories = let
    Source = Snowflake.Databases("dlhdzca-bab11165.snowflakecomputing.com","READONLY"),
    FABRIKAM_SUPPLIERS_Database = Source{[Name="FABRIKAM_SUPPLIERS",Kind="Database"]}[Data],
    PUBLIC_Schema = FABRIKAM_SUPPLIERS_Database{[Name="PUBLIC",Kind="Schema"]}[Data],
    SUPPLIER_CATEGORIES_Table = PUBLIC_Schema{[Name="SUPPLIER_CATEGORIES",Kind="Table"]}[Data],
    #"Removed Duplicates" = Table.Distinct(SUPPLIER_CATEGORIES_Table, {"SupplierCategoryID"})
in
    #"Removed Duplicates";
shared Suppliers = let
    Source = Snowflake.Databases("dlhdzca-bab11165.snowflakecomputing.com","READONLY"),
    FABRIKAM_SUPPLIERS_Database = Source{[Name="FABRIKAM_SUPPLIERS",Kind="Database"]}[Data],
    PUBLIC_Schema = FABRIKAM_SUPPLIERS_Database{[Name="PUBLIC",Kind="Schema"]}[Data],
    SUPPLIERS_Table = PUBLIC_Schema{[Name="SUPPLIERS",Kind="Table"]}[Data],
    #"Changed Type" = Table.TransformColumnTypes(SUPPLIERS_Table,{{"SupplierCategoryID", Int64.Type}})
in
    #"Changed Type";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "Supplier_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared Supplier = let
  Source = Table.NestedJoin(Suppliers, {"SupplierCategoryID"}, SupplierCategories, {"SupplierCategoryID"}, "STG_SUPPLIER_CATEGORIES", JoinKind.LeftOuter),
  #"Expanded STG_SUPPLIER_CATEGORIES" = Table.ExpandTableColumn(Source, "STG_SUPPLIER_CATEGORIES", {"SupplierCategoryName"}, {"SupplierCategoryName"}),
    #"Removed Other Columns" = Table.SelectColumns(#"Expanded STG_SUPPLIER_CATEGORIES",{"SupplierID", "SupplierName", "SupplierCategoryID", "WebsiteURL", "SupplierCategoryName"}),
    #"Changed Type" = Table.TransformColumnTypes(#"Removed Other Columns",{{"SupplierID", Int64.Type}})
in
    #"Changed Type";
[BindToDefaultDestination = true]
shared PO = let
    Source = Snowflake.Databases("dlhdzca-bab11165.snowflakecomputing.com","READONLY"),
    FABRIKAM_SUPPLIERS_Database = Source{[Name="FABRIKAM_SUPPLIERS",Kind="Database"]}[Data],
    PUBLIC_Schema = FABRIKAM_SUPPLIERS_Database{[Name="PUBLIC",Kind="Schema"]}[Data],
    ORDERS_Table = PUBLIC_Schema{[Name="ORDERS",Kind="Table"]}[Data],
    #"Merged Queries" = Table.NestedJoin(ORDERS_Table, {"PurchaseOrderID"}, POLineItems, {"PurchaseOrderID"}, "PO Line Items", JoinKind.Inner),
    #"Expanded PO Line Items" = Table.ExpandTableColumn(#"Merged Queries", "PO Line Items", {"PurchaseOrderLineID", "StockItemID", "OrderedOuters", "ReceivedOuters", "ExpectedUnitPricePerOuter"}, {"PurchaseOrderLineID", "StockItemID", "OrderedOuters", "ReceivedOuters", "ExpectedUnitPricePerOuter"}),
    #"Changed Type" = Table.TransformColumnTypes(#"Expanded PO Line Items",{{"ContactPersonID", Int64.Type}, {"SupplierID", Int64.Type}, {"PurchaseOrderID", Int64.Type}, {"PurchaseOrderLineID", Int64.Type}, {"StockItemID", Int64.Type}}),
    #"Removed Other Columns" = Table.SelectColumns(#"Changed Type",{"PurchaseOrderID", "OrderDate", "ContactPersonID", "ExpectedDeliveryDate", "PurchaseOrderLineID", "StockItemID", "OrderedOuters", "ExpectedUnitPricePerOuter"})
in
    #"Removed Other Columns";
shared POLineItems = let
    Source = Snowflake.Databases("dlhdzca-bab11165.snowflakecomputing.com","READONLY"),
    FABRIKAM_SUPPLIERS_Database = Source{[Name="FABRIKAM_SUPPLIERS",Kind="Database"]}[Data],
    PUBLIC_Schema = FABRIKAM_SUPPLIERS_Database{[Name="PUBLIC",Kind="Schema"]}[Data],
    ORDERLINES_Table = PUBLIC_Schema{[Name="ORDERLINES",Kind="Table"]}[Data]
in
    ORDERLINES_Table;
shared Supplier_DataDestination = let
  Pattern = Lakehouse.Contents([CreateNavigationProperties = false, EnableFolding = false, HierarchicalNavigation = null]),
  Navigation_1 = Pattern{[workspaceId = "19adf3b4-de34-46e4-aa76-eef2e2b8bf3a"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "d419e30b-a92b-41d7-a97d-f4c33830c2f2"]}[Data],
  TableNavigation = Navigation_2{[Id = "Supplier", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
shared DefaultDestination = let
  Source = Lakehouse.Contents([CreateNavigationProperties = false, EnableFolding = false, HierarchicalNavigation = null]),
  #"Navigation 1" = Source{[workspaceId = "19adf3b4-de34-46e4-aa76-eef2e2b8bf3a"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "d419e30b-a92b-41d7-a97d-f4c33830c2f2"]}[Data]
in
  #"Navigation 2";
