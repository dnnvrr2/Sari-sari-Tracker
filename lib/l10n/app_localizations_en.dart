// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sari-Sari Tracker';

  @override
  String get welcomeTitle => 'Choose your language';

  @override
  String get welcomeSubtitle => 'You can change this anytime in Settings.';

  @override
  String get languageBisaya => 'Bisaya (Cebuano)';

  @override
  String get languageEnglish => 'English';

  @override
  String get continueLabel => 'Continue';

  @override
  String get navSell => 'Sell';

  @override
  String get navItems => 'Items';

  @override
  String get navReport => 'Report';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonAll => 'All';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonOk => 'OK';

  @override
  String get commonBack => 'Back';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonRestore => 'Restore';

  @override
  String get catDrinks => 'Drinks';

  @override
  String get catSnacks => 'Snacks';

  @override
  String get catCannedGoods => 'Canned Goods';

  @override
  String get catNoodles => 'Noodles';

  @override
  String get catCoffeeMilk => 'Coffee & Milk';

  @override
  String get catRiceGrains => 'Rice & Grains';

  @override
  String get catCondiments => 'Condiments & Cooking';

  @override
  String get catToiletries => 'Toiletries';

  @override
  String get catHousehold => 'Household';

  @override
  String get catOther => 'Other';

  @override
  String get itemsTitle => 'Items';

  @override
  String get itemsAdd => 'Add Item';

  @override
  String get itemsEdit => 'Edit Item';

  @override
  String get itemsDelete => 'Delete Item';

  @override
  String get itemsDeletedList => 'Deleted Items';

  @override
  String get itemsRestore => 'Restore Item';

  @override
  String get itemsSearchHint => 'Search items...';

  @override
  String get itemsEmptyTitle => 'No items yet';

  @override
  String get itemsEmptyMessage =>
      'Add your store items so you can start recording sales.';

  @override
  String get itemsNoMatchesTitle => 'No matching items';

  @override
  String get itemsNoMatchesMessage =>
      'Try a different search word or category.';

  @override
  String get itemsLowStock => 'Low stock';

  @override
  String get itemsOutOfStock => 'Out of stock';

  @override
  String itemsNegativeStockWarning(int count) {
    return 'Stock is $count. Please check and fix the count.';
  }

  @override
  String itemsStockLeft(int count) {
    return '$count pcs left';
  }

  @override
  String get itemsAddStock => 'Add Stock';

  @override
  String get itemsFixStock => 'Fix Stock';

  @override
  String get itemsManageCategories => 'Categories';

  @override
  String get itemsAddCategory => 'Add Category';

  @override
  String get itemsCategoryName => 'Category name';

  @override
  String get itemsChooseIcon => 'Choose icon';

  @override
  String get itemsDeleteConfirmTitle => 'Delete this item?';

  @override
  String itemsDeleteConfirmBody(String name) {
    return 'Past sales for \"$name\" will stay in your reports. You can restore it later on the Main Phone.';
  }

  @override
  String get itemsAddStockPrompt => 'How much stock are you adding?';

  @override
  String get itemsAddStockBy => 'Add by';

  @override
  String get itemsAddStockQuantity => 'Quantity to add';

  @override
  String itemsAddStockSummary(int added, int total) {
    return 'Adding $added pcs -> New stock: $total pcs';
  }

  @override
  String get itemsFixStockTitle => 'Fix Stock Count';

  @override
  String itemsFixStockPrompt(String name) {
    return 'Enter the actual number of pieces you counted on the shelf for \"$name\".';
  }

  @override
  String get itemsFixStockActualCount => 'Actual stock on hand (pieces)';

  @override
  String itemsFixStockCurrent(int count) {
    return 'Current recorded stock: $count pcs';
  }

  @override
  String get itemsDeletedEmpty => 'No deleted items.';

  @override
  String itemsRestoredMessage(String name) {
    return '\"$name\" has been restored.';
  }

  @override
  String get itemsCategoryBuiltIn => 'Built-in';

  @override
  String get itemsCategoryCustom => 'Custom';

  @override
  String get itemsEditCategory => 'Edit Category';

  @override
  String get itemsDeleteCategoryTitle => 'Delete this category?';

  @override
  String itemsDeleteCategoryBody(String name) {
    return 'Items using \"$name\" will keep their details, and you can assign them another category anytime.';
  }

  @override
  String get itemsPhotoUpdated => 'Photo saved.';

  @override
  String get itemsPhotoError =>
      'Could not load that image. Please try another photo.';

  @override
  String itemsCountSummary(int count) {
    return '$count items';
  }

  @override
  String get itemsOnlyPositiveNumber => 'Please enter a number greater than 0.';

  @override
  String get itemFieldPhoto => 'Photo';

  @override
  String get itemPhotoCamera => 'Take Photo';

  @override
  String get itemPhotoGallery => 'Choose Photo';

  @override
  String get itemPhotoPickFile => 'Choose File';

  @override
  String get itemPhotoRemove => 'Remove Photo';

  @override
  String get itemFieldName => 'Item name';

  @override
  String get itemFieldCategory => 'Category';

  @override
  String get itemFieldSellingPrice => 'Selling price (per piece)';

  @override
  String get itemFieldCostPrice => 'Cost price (optional)';

  @override
  String get itemFieldStock => 'Current stock (pieces)';

  @override
  String get itemFieldLowStockLevel => 'Low-stock warning level';

  @override
  String get itemTingiToggle => 'Also sell per pack';

  @override
  String get itemFieldPiecesPerPack => 'Pieces per pack';

  @override
  String get itemFieldPackSellingPrice => 'Pack selling price';

  @override
  String get itemFieldPackCostPrice => 'Pack cost price (optional)';

  @override
  String get unitPiece => 'Piece';

  @override
  String get unitPack => 'Pack';

  @override
  String get unitPerPiece => 'per piece';

  @override
  String unitPerPack(int count) {
    return 'per pack ($count pcs)';
  }

  @override
  String get sellTitle => 'Sell';

  @override
  String get sellEmptyCatalogTitle => 'No items to sell yet';

  @override
  String get sellEmptyCatalogMessage => 'Go to Items to add products first.';

  @override
  String get sellCartEmptyTitle => 'No items in this sale';

  @override
  String get sellCartEmptyMessage => 'Tap any item to add it here.';

  @override
  String get sellCurrentSale => 'Current Sale';

  @override
  String get sellTotal => 'Total';

  @override
  String get sellCashReceived => 'Cash received (optional)';

  @override
  String get sellChange => 'Change';

  @override
  String sellCashShort(String amount) {
    return 'Cash is short by $amount';
  }

  @override
  String get sellSaveSale => 'Save Sale';

  @override
  String sellSavedMessage(String amount) {
    return 'Sale saved ($amount)';
  }

  @override
  String get sellUndoneMessage => 'Sale undone and stock returned.';

  @override
  String get sellClearCart => 'Clear';

  @override
  String get sellChooseUnit => 'How is this sold?';

  @override
  String get sellGoToItems => 'Go to Items';

  @override
  String get sellAddPiece => '+ Piece';

  @override
  String get sellAddPack => '+ Pack';

  @override
  String sellViewSale(int count) {
    return 'View Sale ($count)';
  }

  @override
  String get sellMovePanelLeft => 'Move panel left';

  @override
  String get sellMovePanelRight => 'Move panel right';

  @override
  String get sellExactCash => 'Exact amount';

  @override
  String get sellWillGoNegative =>
      'Note: Stock will go below 0, but the sale will still be saved.';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportToday => 'Today';

  @override
  String get reportThisWeek => 'This Week';

  @override
  String get reportThisMonth => 'This Month';

  @override
  String get reportCustomDates => 'Custom Dates';

  @override
  String get reportTotalSales => 'Total Sales';

  @override
  String get reportItemsSold => 'Items Sold';

  @override
  String get reportEstimatedProfit => 'Estimated Profit';

  @override
  String reportProfitNote(int costed, int total) {
    return 'Counted only from $costed of $total sold items that have a cost price.';
  }

  @override
  String get reportProfitNone =>
      'Add cost prices to your items to see estimated profit.';

  @override
  String get reportBestSellers => 'Best Sellers';

  @override
  String get reportLowStock => 'Low Stock';

  @override
  String get reportSalesHistory => 'Sales History';

  @override
  String get reportExportCsv => 'Export CSV';

  @override
  String get reportVoidSale => 'Void Sale';

  @override
  String get reportVoided => 'Voided';

  @override
  String get reportVoidConfirmTitle => 'Void this sale?';

  @override
  String get reportVoidConfirmBody =>
      'This sale will be marked voided and all items will be returned to stock.';

  @override
  String get reportNoSalesTitle => 'No sales in this period';

  @override
  String get reportNoSalesMessage => 'Sales you record will appear here.';

  @override
  String get reportNoBestSellers => 'No best sellers yet for this period.';

  @override
  String get reportAllStockHealthy => 'All items have enough stock.';

  @override
  String get reportSaleDetails => 'Sale Details';

  @override
  String get reportStatusActive => 'Completed';

  @override
  String reportSoldSummary(int units, String amount) {
    return '$units sold · $amount';
  }

  @override
  String reportCsvSaved(String path) {
    return 'CSV saved to $path';
  }

  @override
  String get reportCsvEmpty => 'There are no sales in this period to export.';

  @override
  String get reportSaleVoidedMessage => 'Sale voided and stock returned.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsStoreSection => 'Store & Language';

  @override
  String get settingsStoreName => 'Store name';

  @override
  String get settingsStoreNameHint => 'e.g., Ate Nena\'s Store';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsDisplaySection => 'Display Options';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsTextSizeSmall => 'Small';

  @override
  String get settingsTextSizeMedium => 'Medium';

  @override
  String get settingsTextSizeLarge => 'Large';

  @override
  String get settingsTextSizeExtraLarge => 'Extra Large';

  @override
  String get settingsItemView => 'Item view';

  @override
  String get settingsViewGrid => 'Grid';

  @override
  String get settingsViewList => 'List';

  @override
  String get settingsItemSize => 'Item size';

  @override
  String get settingsSalePanelSide => 'Sale panel side (tablet & desktop)';

  @override
  String get settingsSideLeft => 'Left';

  @override
  String get settingsSideRight => 'Right';

  @override
  String get settingsLivePreview => 'Preview';

  @override
  String get settingsResetDisplay => 'Reset to default';

  @override
  String get settingsBackupSection => 'Backup & Restore';

  @override
  String get settingsBackupReminder =>
      'Reminder: Back up your store regularly so you never lose your records.';

  @override
  String settingsLastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String get settingsNeverBackedUp => 'No backup created yet.';

  @override
  String get settingsBackupNow => 'Create Backup';

  @override
  String get settingsRestoreBackup => 'Restore Backup';

  @override
  String get settingsRestoreHelperBlocked =>
      'Restore can only be done on the Main Phone. Restore there and this device will sync fresh automatically.';

  @override
  String get settingsDeviceName => 'This device\'s name';

  @override
  String get settingsStoreSaved => 'Store name saved.';

  @override
  String get settingsDisplayResetDone => 'Display options reset to default.';

  @override
  String settingsBackupOverdue(int days) {
    return 'It has been more than $days days since your last backup. Please back up now.';
  }

  @override
  String settingsBackupCreated(String path) {
    return 'Backup saved to $path';
  }

  @override
  String get settingsRestoreConfirmTitle => 'Restore this backup?';

  @override
  String settingsRestoreConfirmBody(String date, int items, int sales) {
    return 'This will replace your current items, sales, photos, and settings with the backup from $date ($items items, $sales sales). Connected family devices will sync fresh automatically.';
  }

  @override
  String get settingsRestoreSuccess => 'Backup restored successfully.';

  @override
  String get settingsRestoreInvalid =>
      'That file is not a valid Sari-Sari Tracker backup.';

  @override
  String get settingsPreviewItemName => '3-in-1 Coffee';

  @override
  String get settingsPreviewStock => '18 pcs left';

  @override
  String settingsTextScalePercent(int percent) {
    return '$percent%';
  }

  @override
  String get syncSectionTitle => 'Local Sync (Family Devices)';

  @override
  String get syncStatusSynced => 'Synced';

  @override
  String syncStatusWaiting(int count) {
    return 'Waiting to sync ($count)';
  }

  @override
  String get syncStatusNotConnected => 'Not connected';

  @override
  String get syncNow => 'Sync Now';

  @override
  String get syncRoleStandalone => 'This device only';

  @override
  String get syncRoleMain => 'Main Phone (Store Records)';

  @override
  String get syncRoleHelper => 'Helper Device';

  @override
  String get syncAllowTitle => 'Allow this phone?';

  @override
  String syncAllowBody(String deviceName) {
    return '\"$deviceName\" wants to connect to your store on this Wi-Fi.';
  }

  @override
  String get syncAllowAction => 'Allow';

  @override
  String get syncDenyAction => 'Deny';

  @override
  String get syncRemoveDevice => 'Remove';

  @override
  String get syncAdvancedTitle => 'Advanced';

  @override
  String get syncManualAddress => 'Main Phone address (IP:port)';

  @override
  String get syncKeyMismatchTitle => 'Different Main Phone detected';

  @override
  String get syncKeyMismatchBody =>
      'The device at this address does not match your saved Main Phone. Only reconnect if you changed your Main Phone.';

  @override
  String get syncReconnectNewMain => 'Reconnect to new Main Phone';

  @override
  String get syncRoleDescription =>
      'Choose how this device works on your home or store Wi-Fi (no internet needed).';

  @override
  String get syncMainPhoneRunning => 'Main Phone sync is active on this Wi-Fi.';

  @override
  String syncMainPhoneAddress(String address) {
    return 'Address for Advanced setup: $address';
  }

  @override
  String get syncPairedDevicesTitle => 'Allowed family devices';

  @override
  String get syncNoPairedDevices => 'No family devices connected yet.';

  @override
  String get syncSearchingMain => 'Looking for Main Phone on this Wi-Fi...';

  @override
  String get syncConnectAction => 'Connect';

  @override
  String get syncPendingApprovalStatus =>
      'Waiting for Main Phone to tap Allow...';

  @override
  String get syncRejectedStatus =>
      'This device was denied or removed by the Main Phone.';

  @override
  String get syncInvalidAddress =>
      'Please enter an address like 192.168.1.10:45821';

  @override
  String get syncForegroundTitle => 'Sari-Sari Store Sync Active';

  @override
  String get syncForegroundBody => 'Ready for family phones on this Wi-Fi.';

  @override
  String get errorRequiredField => 'Please fill this in.';

  @override
  String get errorInvalidPrice => 'Please enter a valid price.';

  @override
  String get errorInvalidWholeNumber => 'Please enter a whole number.';

  @override
  String get errorPackSizeTooSmall => 'A pack must have at least 2 pieces.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';
}
