// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Cebuano (`ceb`).
class AppLocalizationsCeb extends AppLocalizations {
  AppLocalizationsCeb([String locale = 'ceb']) : super(locale);

  @override
  String get appTitle => 'Sari-Sari Tracker';

  @override
  String get welcomeTitle => 'Pilia ang imong pinulongan';

  @override
  String get welcomeSubtitle => 'Pwede kini usbon bisan kanus-a sa Settings.';

  @override
  String get languageBisaya => 'Bisaya (Cebuano)';

  @override
  String get languageEnglish => 'English';

  @override
  String get continueLabel => 'Padayon';

  @override
  String get navSell => 'Ibaligya';

  @override
  String get navItems => 'Mga Paninda';

  @override
  String get navReport => 'Report';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Kansela';

  @override
  String get commonDelete => 'Papasa';

  @override
  String get commonEdit => 'Usba';

  @override
  String get commonAdd => 'Idugang';

  @override
  String get commonClose => 'Sirad-i';

  @override
  String get commonConfirm => 'Kumpirma';

  @override
  String get commonUndo => 'Ibalik';

  @override
  String get commonAll => 'Tanan';

  @override
  String get commonSearch => 'Pangita';

  @override
  String get commonReset => 'I-reset';

  @override
  String get commonOk => 'OK';

  @override
  String get commonBack => 'Balik';

  @override
  String get commonYes => 'Oo';

  @override
  String get commonNo => 'Dili';

  @override
  String get commonOptional => 'Opsyonal';

  @override
  String get commonRestore => 'Ibalik';

  @override
  String get catDrinks => 'Mga Ilimnon';

  @override
  String get catSnacks => 'Snacks / Tsitsirya';

  @override
  String get catCannedGoods => 'Delata';

  @override
  String get catNoodles => 'Noodles';

  @override
  String get catCoffeeMilk => 'Kape ug Gatas';

  @override
  String get catRiceGrains => 'Bugas ug Mais';

  @override
  String get catCondiments => 'Panakot ug Pangluto';

  @override
  String get catToiletries => 'Panglimpyo sa Lawas';

  @override
  String get catHousehold => 'Gamit sa Balay';

  @override
  String get catOther => 'Uban pa';

  @override
  String get itemsTitle => 'Mga Paninda';

  @override
  String get itemsAdd => 'Idugang ang Paninda';

  @override
  String get itemsEdit => 'Usba ang Paninda';

  @override
  String get itemsDelete => 'Papasa ang Paninda';

  @override
  String get itemsDeletedList => 'Mga Gipapas nga Paninda';

  @override
  String get itemsRestore => 'Ibalik ang Paninda';

  @override
  String get itemsSearchHint => 'Pangita og paninda...';

  @override
  String get itemsEmptyTitle => 'Wala pay paninda';

  @override
  String get itemsEmptyMessage =>
      'Idugang una ang imong mga paninda aron makasugod og baligya.';

  @override
  String get itemsNoMatchesTitle => 'Walay nakita nga paninda';

  @override
  String get itemsNoMatchesMessage => 'Sulayi og lain nga pulong o kategorya.';

  @override
  String get itemsLowStock => 'Hapit na mahurot';

  @override
  String get itemsOutOfStock => 'Nahurot na';

  @override
  String itemsNegativeStockWarning(int count) {
    return 'Sobra ang nabaligya ($count buok). Palihug i-check ug tarunga ang stock.';
  }

  @override
  String itemsStockLeft(int count) {
    return '$count buok nahibilin';
  }

  @override
  String get itemsAddStock => 'Dugang Stock';

  @override
  String get itemsFixStock => 'Tarunga ang Stock';

  @override
  String get itemsManageCategories => 'Mga Kategorya';

  @override
  String get itemsAddCategory => 'Dugang Kategorya';

  @override
  String get itemsCategoryName => 'Ngalan sa kategorya';

  @override
  String get itemsChooseIcon => 'Pili og icon';

  @override
  String get itemsDeleteConfirmTitle => 'Papason kini nga paninda?';

  @override
  String itemsDeleteConfirmBody(String name) {
    return 'Magpabilin sa Report ang mga nangaging halin sa \"$name\". Pwede kini ibalik sa Main Phone.';
  }

  @override
  String get itemsAddStockPrompt => 'Pila ka stock ang imong idugang?';

  @override
  String get itemsAddStockBy => 'Idugang pinaagi sa';

  @override
  String get itemsAddStockQuantity => 'Gidaghanon nga idugang';

  @override
  String itemsAddStockSummary(int added, int total) {
    return 'Magdugang og $added buok -> Bag-ong stock: $total buok';
  }

  @override
  String get itemsFixStockTitle => 'Tarunga ang Ihap sa Stock';

  @override
  String itemsFixStockPrompt(String name) {
    return 'Ibutang ang tinuod nga ihap sa mga buok nga naa karon sa estante para sa \"$name\".';
  }

  @override
  String get itemsFixStockActualCount =>
      'Tinuod nga stock karon (pila ka buok)';

  @override
  String itemsFixStockCurrent(int count) {
    return 'Naka-rekord nga stock karon: $count buok';
  }

  @override
  String get itemsDeletedEmpty => 'Walay gipapas nga paninda.';

  @override
  String itemsRestoredMessage(String name) {
    return 'Nabalik na ang \"$name\".';
  }

  @override
  String get itemsCategoryBuiltIn => 'Daang kategorya';

  @override
  String get itemsCategoryCustom => 'Imong gidugang';

  @override
  String get itemsEditCategory => 'Usba ang Kategorya';

  @override
  String get itemsDeleteCategoryTitle => 'Papason kini nga kategorya?';

  @override
  String itemsDeleteCategoryBody(String name) {
    return 'Magpabilin ang mga paninda sa \"$name\", ug pwede nimo silang ibalhin sa laing kategorya bisan kanus-a.';
  }

  @override
  String get itemsPhotoUpdated => 'Na-save ang litrato.';

  @override
  String get itemsPhotoError =>
      'Dili mabasa ang litrato. Palihug sulayi og lain.';

  @override
  String itemsCountSummary(int count) {
    return '$count ka paninda';
  }

  @override
  String get itemsOnlyPositiveNumber =>
      'Palihug butangi og numero nga labaw sa 0.';

  @override
  String get itemFieldPhoto => 'Litrato';

  @override
  String get itemPhotoCamera => 'Kuha og Litrato';

  @override
  String get itemPhotoGallery => 'Pili sa Gallery';

  @override
  String get itemPhotoPickFile => 'Pili og File';

  @override
  String get itemPhotoRemove => 'Tangtanga ang Litrato';

  @override
  String get itemFieldName => 'Ngalan sa paninda';

  @override
  String get itemFieldCategory => 'Kategorya';

  @override
  String get itemFieldSellingPrice => 'Presyo sa baligya (kada buok)';

  @override
  String get itemFieldCostPrice => 'Puhunan (opsyonal)';

  @override
  String get itemFieldStock => 'Stock karon (pila ka buok)';

  @override
  String get itemFieldLowStockLevel => 'Pahibalo kon hapit na mahurot';

  @override
  String get itemTingiToggle => 'Ibaligya sab kada pack';

  @override
  String get itemFieldPiecesPerPack => 'Pila ka buok sa usa ka pack';

  @override
  String get itemFieldPackSellingPrice => 'Presyo sa usa ka pack';

  @override
  String get itemFieldPackCostPrice => 'Puhunan sa usa ka pack (opsyonal)';

  @override
  String get unitPiece => 'Buok';

  @override
  String get unitPack => 'Pack';

  @override
  String get unitPerPiece => 'kada buok';

  @override
  String unitPerPack(int count) {
    return 'kada pack ($count buok)';
  }

  @override
  String get sellTitle => 'Ibaligya';

  @override
  String get sellEmptyCatalogTitle => 'Wala pay mabaligya';

  @override
  String get sellEmptyCatalogMessage =>
      'Adto una sa Mga Paninda aron magdugang og produkto.';

  @override
  String get sellCartEmptyTitle => 'Walay sulod ang listahan';

  @override
  String get sellCartEmptyMessage =>
      'Pindota ang bisan unsang paninda aron idugang diri.';

  @override
  String get sellCurrentSale => 'Paliton Karon';

  @override
  String get sellTotal => 'Total';

  @override
  String get sellCashReceived => 'Kwarta nga nadawat (opsyonal)';

  @override
  String get sellChange => 'Sukli';

  @override
  String sellCashShort(String amount) {
    return 'Kulang og $amount ang bayad';
  }

  @override
  String get sellSaveSale => 'Save ang Halin';

  @override
  String sellSavedMessage(String amount) {
    return 'Na-save ang halin ($amount)';
  }

  @override
  String get sellUndoneMessage => 'Gi-balik ang halin ug ang stock.';

  @override
  String get sellClearCart => 'Hawani';

  @override
  String get sellChooseUnit => 'Unsaon pagbaligya?';

  @override
  String get sellGoToItems => 'Adto sa Mga Paninda';

  @override
  String get sellAddPiece => '+ Buok';

  @override
  String get sellAddPack => '+ Pack';

  @override
  String sellViewSale(int count) {
    return 'Tan-awa ($count)';
  }

  @override
  String get sellMovePanelLeft => 'Ibalhin sa wala';

  @override
  String get sellMovePanelRight => 'Ibalhin sa tuo';

  @override
  String get sellExactCash => 'Sakto ang bayad';

  @override
  String get sellWillGoNegative =>
      'Pahibalo: Mo-ubos sa 0 ang stock, pero ma-save gihapon ang halin.';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportToday => 'Karong Adlawa';

  @override
  String get reportThisWeek => 'Karong Semanaha';

  @override
  String get reportThisMonth => 'Karong Bulana';

  @override
  String get reportCustomDates => 'Pili og Petsa';

  @override
  String get reportTotalSales => 'Total nga Halin';

  @override
  String get reportItemsSold => 'Mga Nabaligya';

  @override
  String get reportEstimatedProfit => 'Banabana nga Ginansya';

  @override
  String reportProfitNote(int costed, int total) {
    return 'Gikwenta lang gikan sa $costed sa $total ka paninda nga naay puhunan.';
  }

  @override
  String get reportProfitNone =>
      'Ibutang ang puhunan sa mga paninda aron makita ang banabana nga ginansya.';

  @override
  String get reportBestSellers => 'Pinakahalin';

  @override
  String get reportLowStock => 'Hapit na Mahurot';

  @override
  String get reportSalesHistory => 'Lista sa mga Halin';

  @override
  String get reportExportCsv => 'I-export sa CSV';

  @override
  String get reportVoidSale => 'I-void ang Halin';

  @override
  String get reportVoided => 'Gi-void';

  @override
  String get reportVoidConfirmTitle => 'I-void kini nga halin?';

  @override
  String get reportVoidConfirmBody =>
      'Markahan kini nga gi-void ug ibalik sa stock ang tanang paninda.';

  @override
  String get reportNoSalesTitle => 'Walay halin niining petsaha';

  @override
  String get reportNoSalesMessage =>
      'Makita diri ang mga halin nga imong ma-save.';

  @override
  String get reportNoBestSellers => 'Wala pay pinakahalin niining petsaha.';

  @override
  String get reportAllStockHealthy => 'Sakto pa ang stock sa tanang paninda.';

  @override
  String get reportSaleDetails => 'Detalye sa Halin';

  @override
  String get reportStatusActive => 'Nahuman';

  @override
  String reportSoldSummary(int units, String amount) {
    return '$units nabaligya · $amount';
  }

  @override
  String reportCsvSaved(String path) {
    return 'Na-save ang CSV sa $path';
  }

  @override
  String get reportCsvEmpty => 'Walay halin niining petsaha nga ma-export.';

  @override
  String get reportSaleVoidedMessage =>
      'Gi-void ang halin ug nabalik ang stock.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsStoreSection => 'Tindahan ug Pinulongan';

  @override
  String get settingsStoreName => 'Ngalan sa tindahan';

  @override
  String get settingsStoreNameHint => 'pananglitan: Tindahan ni Ate Nena';

  @override
  String get settingsLanguage => 'Pinulongan';

  @override
  String get settingsDisplaySection => 'Hitsura sa Screen';

  @override
  String get settingsTextSize => 'Gidak-on sa letra';

  @override
  String get settingsTextSizeSmall => 'Gamay';

  @override
  String get settingsTextSizeMedium => 'Sakto lang';

  @override
  String get settingsTextSizeLarge => 'Dako';

  @override
  String get settingsTextSizeExtraLarge => 'Dako kaayo';

  @override
  String get settingsItemView => 'Pagtan-aw sa paninda';

  @override
  String get settingsViewGrid => 'Grid';

  @override
  String get settingsViewList => 'Lista';

  @override
  String get settingsItemSize => 'Gidak-on sa kahon';

  @override
  String get settingsSalePanelSide =>
      'Posisyon sa listahan sa paliton (tablet ug computer)';

  @override
  String get settingsSideLeft => 'Wala';

  @override
  String get settingsSideRight => 'Tuo';

  @override
  String get settingsLivePreview => 'Tan-awon (Preview)';

  @override
  String get settingsResetDisplay => 'Ibalik sa Default';

  @override
  String get settingsBackupSection => 'Backup ug Restore';

  @override
  String get settingsBackupReminder =>
      'Pahinumdom: Pag-backup og regular aron dili mawala ang imong mga rekord.';

  @override
  String settingsLastBackup(String date) {
    return 'Katapusang backup: $date';
  }

  @override
  String get settingsNeverBackedUp => 'Wala pa nakahimo og backup.';

  @override
  String get settingsBackupNow => 'Himo og Backup';

  @override
  String get settingsRestoreBackup => 'I-restore ang Backup';

  @override
  String get settingsRestoreHelperBlocked =>
      'Sa Main Phone ra pwede mag-restore. Pag-restore didto ug kining cellphone mo-sync og bag-o nga kopya.';

  @override
  String get settingsDeviceName => 'Ngalan niining device';

  @override
  String get settingsStoreSaved => 'Na-save ang ngalan sa tindahan.';

  @override
  String get settingsDisplayResetDone =>
      'Nabalik na sa default ang hitsura sa screen.';

  @override
  String settingsBackupOverdue(int days) {
    return 'Milabay na og sobra sa $days ka adlaw sukad sa imong katapusang backup. Palihug pag-backup na karon.';
  }

  @override
  String settingsBackupCreated(String path) {
    return 'Na-save ang backup sa $path';
  }

  @override
  String get settingsRestoreConfirmTitle => 'I-restore kini nga backup?';

  @override
  String settingsRestoreConfirmBody(String date, int items, int sales) {
    return 'Ilisan niini ang imong mga paninda, halin, litrato, ug settings gikan sa backup petsa $date ($items ka paninda, $sales ka halin). Ang mga konektado nga cellphone sa pamilya mo-sync og bag-o nga kopya.';
  }

  @override
  String get settingsRestoreSuccess => 'Malampuson nga na-restore ang backup.';

  @override
  String get settingsRestoreInvalid =>
      'Dili sakto nga Sari-Sari Tracker backup kana nga file.';

  @override
  String get settingsPreviewItemName => 'Kape 3-in-1';

  @override
  String get settingsPreviewStock => '18 buok nahibilin';

  @override
  String settingsTextScalePercent(int percent) {
    return '$percent%';
  }

  @override
  String get syncSectionTitle => 'Local Sync (Mga Cellphone sa Pamilya)';

  @override
  String get syncStatusSynced => 'Na-sync na';

  @override
  String syncStatusWaiting(int count) {
    return 'Naghulat i-sync ($count)';
  }

  @override
  String get syncStatusNotConnected => 'Walay koneksyon';

  @override
  String get syncNow => 'I-sync Karon';

  @override
  String get syncRoleStandalone => 'Kini ra nga device';

  @override
  String get syncRoleMain => 'Main Phone (Opisyal nga Rekord)';

  @override
  String get syncRoleHelper => 'Kauban nga Device';

  @override
  String get syncAllowTitle => 'Tugotan kini nga cellphone?';

  @override
  String syncAllowBody(String deviceName) {
    return 'Gusto mokonek ang \"$deviceName\" sa imong tindahan pinaagi niining Wi-Fi.';
  }

  @override
  String get syncAllowAction => 'Tugoti';

  @override
  String get syncDenyAction => 'Ayaw';

  @override
  String get syncRemoveDevice => 'Tangtanga';

  @override
  String get syncAdvancedTitle => 'Advanced';

  @override
  String get syncManualAddress => 'Address sa Main Phone (IP:port)';

  @override
  String get syncKeyMismatchTitle => 'Lahi nga Main Phone ang nakita';

  @override
  String get syncKeyMismatchBody =>
      'Dili pareho sa naka-save nga Main Phone ang device niining address. Sumpay lang kon nag-ilis ka og Main Phone.';

  @override
  String get syncReconnectNewMain => 'Sumpay sa bag-ong Main Phone';

  @override
  String get syncRoleDescription =>
      'Pilia kon unsa ang papel niining device sa inyong Wi-Fi o hotspot (dili kinahanglan og internet).';

  @override
  String get syncMainPhoneRunning =>
      'Nagdagan na ang sync sa Main Phone niining Wi-Fi.';

  @override
  String syncMainPhoneAddress(String address) {
    return 'Address para sa Advanced: $address';
  }

  @override
  String get syncPairedDevicesTitle => 'Mga gitugotan nga device sa pamilya';

  @override
  String get syncNoPairedDevices => 'Wala pay nakakonek nga device sa pamilya.';

  @override
  String get syncSearchingMain => 'Nangita sa Main Phone niining Wi-Fi...';

  @override
  String get syncConnectAction => 'Sumpay';

  @override
  String get syncPendingApprovalStatus =>
      'Naghulat nga i-tugot sa Main Phone...';

  @override
  String get syncRejectedStatus =>
      'Gibalibaran o gitangtang kini nga device sa Main Phone.';

  @override
  String get syncInvalidAddress =>
      'Palihug butangi og address sama sa 192.168.1.10:45821';

  @override
  String get syncForegroundTitle => 'Nagdagan ang Store Sync';

  @override
  String get syncForegroundBody =>
      'Andam na para sa mga cellphone sa pamilya niining Wi-Fi.';

  @override
  String get errorRequiredField => 'Palihug sulati kini.';

  @override
  String get errorInvalidPrice => 'Palihug butangi og sakto nga presyo.';

  @override
  String get errorInvalidWholeNumber => 'Palihug butangi og tibuok nga numero.';

  @override
  String get errorPackSizeTooSmall =>
      'Kinahanglan labing menos 2 ka buok sa usa ka pack.';

  @override
  String get errorGeneric => 'Naay gamay nga problema. Palihug sulayi og usab.';
}
