import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ceb.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ceb'),
    Locale('en'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Sari-Sari Tracker'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get welcomeSubtitle;

  /// No description provided for @languageBisaya.
  ///
  /// In en, this message translates to:
  /// **'Bisaya (Cebuano)'**
  String get languageBisaya;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @navSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get navSell;

  /// No description provided for @navItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get navItems;

  /// No description provided for @navReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navReport;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get commonRestore;

  /// No description provided for @catDrinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get catDrinks;

  /// No description provided for @catSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get catSnacks;

  /// No description provided for @catCannedGoods.
  ///
  /// In en, this message translates to:
  /// **'Canned Goods'**
  String get catCannedGoods;

  /// No description provided for @catNoodles.
  ///
  /// In en, this message translates to:
  /// **'Noodles'**
  String get catNoodles;

  /// No description provided for @catCoffeeMilk.
  ///
  /// In en, this message translates to:
  /// **'Coffee & Milk'**
  String get catCoffeeMilk;

  /// No description provided for @catRiceGrains.
  ///
  /// In en, this message translates to:
  /// **'Rice & Grains'**
  String get catRiceGrains;

  /// No description provided for @catCondiments.
  ///
  /// In en, this message translates to:
  /// **'Condiments & Cooking'**
  String get catCondiments;

  /// No description provided for @catToiletries.
  ///
  /// In en, this message translates to:
  /// **'Toiletries'**
  String get catToiletries;

  /// No description provided for @catHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get catHousehold;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @itemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsTitle;

  /// No description provided for @itemsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get itemsAdd;

  /// No description provided for @itemsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get itemsEdit;

  /// No description provided for @itemsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get itemsDelete;

  /// No description provided for @itemsDeletedList.
  ///
  /// In en, this message translates to:
  /// **'Deleted Items'**
  String get itemsDeletedList;

  /// No description provided for @itemsRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Item'**
  String get itemsRestore;

  /// No description provided for @itemsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get itemsSearchHint;

  /// No description provided for @itemsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get itemsEmptyTitle;

  /// No description provided for @itemsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your store items so you can start recording sales.'**
  String get itemsEmptyMessage;

  /// No description provided for @itemsNoMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get itemsNoMatchesTitle;

  /// No description provided for @itemsNoMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search word or category.'**
  String get itemsNoMatchesMessage;

  /// No description provided for @itemsLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get itemsLowStock;

  /// No description provided for @itemsOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get itemsOutOfStock;

  /// No description provided for @itemsNegativeStockWarning.
  ///
  /// In en, this message translates to:
  /// **'Stock is {count}. Please check and fix the count.'**
  String itemsNegativeStockWarning(int count);

  /// No description provided for @itemsStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} pcs left'**
  String itemsStockLeft(int count);

  /// No description provided for @itemsAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add Stock'**
  String get itemsAddStock;

  /// No description provided for @itemsFixStock.
  ///
  /// In en, this message translates to:
  /// **'Fix Stock'**
  String get itemsFixStock;

  /// No description provided for @itemsManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get itemsManageCategories;

  /// No description provided for @itemsAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get itemsAddCategory;

  /// No description provided for @itemsCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get itemsCategoryName;

  /// No description provided for @itemsChooseIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get itemsChooseIcon;

  /// No description provided for @itemsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get itemsDeleteConfirmTitle;

  /// No description provided for @itemsDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Past sales for \"{name}\" will stay in your reports. You can restore it later on the Main Phone.'**
  String itemsDeleteConfirmBody(String name);

  /// No description provided for @itemsAddStockPrompt.
  ///
  /// In en, this message translates to:
  /// **'How much stock are you adding?'**
  String get itemsAddStockPrompt;

  /// No description provided for @itemsAddStockBy.
  ///
  /// In en, this message translates to:
  /// **'Add by'**
  String get itemsAddStockBy;

  /// No description provided for @itemsAddStockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity to add'**
  String get itemsAddStockQuantity;

  /// No description provided for @itemsAddStockSummary.
  ///
  /// In en, this message translates to:
  /// **'Adding {added} pcs -> New stock: {total} pcs'**
  String itemsAddStockSummary(int added, int total);

  /// No description provided for @itemsFixStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Fix Stock Count'**
  String get itemsFixStockTitle;

  /// No description provided for @itemsFixStockPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the actual number of pieces you counted on the shelf for \"{name}\".'**
  String itemsFixStockPrompt(String name);

  /// No description provided for @itemsFixStockActualCount.
  ///
  /// In en, this message translates to:
  /// **'Actual stock on hand (pieces)'**
  String get itemsFixStockActualCount;

  /// No description provided for @itemsFixStockCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current recorded stock: {count} pcs'**
  String itemsFixStockCurrent(int count);

  /// No description provided for @itemsDeletedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deleted items.'**
  String get itemsDeletedEmpty;

  /// No description provided for @itemsRestoredMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" has been restored.'**
  String itemsRestoredMessage(String name);

  /// No description provided for @itemsCategoryBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get itemsCategoryBuiltIn;

  /// No description provided for @itemsCategoryCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get itemsCategoryCustom;

  /// No description provided for @itemsEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get itemsEditCategory;

  /// No description provided for @itemsDeleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get itemsDeleteCategoryTitle;

  /// No description provided for @itemsDeleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Items using \"{name}\" will keep their details, and you can assign them another category anytime.'**
  String itemsDeleteCategoryBody(String name);

  /// No description provided for @itemsPhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Photo saved.'**
  String get itemsPhotoUpdated;

  /// No description provided for @itemsPhotoError.
  ///
  /// In en, this message translates to:
  /// **'Could not load that image. Please try another photo.'**
  String get itemsPhotoError;

  /// No description provided for @itemsCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCountSummary(int count);

  /// No description provided for @itemsOnlyPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a number greater than 0.'**
  String get itemsOnlyPositiveNumber;

  /// No description provided for @itemFieldPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get itemFieldPhoto;

  /// No description provided for @itemPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get itemPhotoCamera;

  /// No description provided for @itemPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose Photo'**
  String get itemPhotoGallery;

  /// No description provided for @itemPhotoPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get itemPhotoPickFile;

  /// No description provided for @itemPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get itemPhotoRemove;

  /// No description provided for @itemFieldName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemFieldName;

  /// No description provided for @itemFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get itemFieldCategory;

  /// No description provided for @itemFieldSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price (per piece)'**
  String get itemFieldSellingPrice;

  /// No description provided for @itemFieldCostPrice.
  ///
  /// In en, this message translates to:
  /// **'Cost price (optional)'**
  String get itemFieldCostPrice;

  /// No description provided for @itemFieldStock.
  ///
  /// In en, this message translates to:
  /// **'Current stock (pieces)'**
  String get itemFieldStock;

  /// No description provided for @itemFieldLowStockLevel.
  ///
  /// In en, this message translates to:
  /// **'Low-stock warning level'**
  String get itemFieldLowStockLevel;

  /// No description provided for @itemTingiToggle.
  ///
  /// In en, this message translates to:
  /// **'Also sell per pack'**
  String get itemTingiToggle;

  /// No description provided for @itemFieldPiecesPerPack.
  ///
  /// In en, this message translates to:
  /// **'Pieces per pack'**
  String get itemFieldPiecesPerPack;

  /// No description provided for @itemFieldPackSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Pack selling price'**
  String get itemFieldPackSellingPrice;

  /// No description provided for @itemFieldPackCostPrice.
  ///
  /// In en, this message translates to:
  /// **'Pack cost price (optional)'**
  String get itemFieldPackCostPrice;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get unitPiece;

  /// No description provided for @unitPack.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get unitPack;

  /// No description provided for @unitPerPiece.
  ///
  /// In en, this message translates to:
  /// **'per piece'**
  String get unitPerPiece;

  /// No description provided for @unitPerPack.
  ///
  /// In en, this message translates to:
  /// **'per pack ({count} pcs)'**
  String unitPerPack(int count);

  /// No description provided for @sellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sellTitle;

  /// No description provided for @sellEmptyCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'No items to sell yet'**
  String get sellEmptyCatalogTitle;

  /// No description provided for @sellEmptyCatalogMessage.
  ///
  /// In en, this message translates to:
  /// **'Go to Items to add products first.'**
  String get sellEmptyCatalogMessage;

  /// No description provided for @sellCartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No items in this sale'**
  String get sellCartEmptyTitle;

  /// No description provided for @sellCartEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap any item to add it here.'**
  String get sellCartEmptyMessage;

  /// No description provided for @sellCurrentSale.
  ///
  /// In en, this message translates to:
  /// **'Current Sale'**
  String get sellCurrentSale;

  /// No description provided for @sellTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get sellTotal;

  /// No description provided for @sellCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received (optional)'**
  String get sellCashReceived;

  /// No description provided for @sellChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get sellChange;

  /// No description provided for @sellCashShort.
  ///
  /// In en, this message translates to:
  /// **'Cash is short by {amount}'**
  String sellCashShort(String amount);

  /// No description provided for @sellSaveSale.
  ///
  /// In en, this message translates to:
  /// **'Save Sale'**
  String get sellSaveSale;

  /// No description provided for @sellSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sale saved ({amount})'**
  String sellSavedMessage(String amount);

  /// No description provided for @sellUndoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Sale undone and stock returned.'**
  String get sellUndoneMessage;

  /// No description provided for @sellClearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get sellClearCart;

  /// No description provided for @sellChooseUnit.
  ///
  /// In en, this message translates to:
  /// **'How is this sold?'**
  String get sellChooseUnit;

  /// No description provided for @sellGoToItems.
  ///
  /// In en, this message translates to:
  /// **'Go to Items'**
  String get sellGoToItems;

  /// No description provided for @sellAddPiece.
  ///
  /// In en, this message translates to:
  /// **'+ Piece'**
  String get sellAddPiece;

  /// No description provided for @sellAddPack.
  ///
  /// In en, this message translates to:
  /// **'+ Pack'**
  String get sellAddPack;

  /// No description provided for @sellViewSale.
  ///
  /// In en, this message translates to:
  /// **'View Sale ({count})'**
  String sellViewSale(int count);

  /// No description provided for @sellMovePanelLeft.
  ///
  /// In en, this message translates to:
  /// **'Move panel left'**
  String get sellMovePanelLeft;

  /// No description provided for @sellMovePanelRight.
  ///
  /// In en, this message translates to:
  /// **'Move panel right'**
  String get sellMovePanelRight;

  /// No description provided for @sellExactCash.
  ///
  /// In en, this message translates to:
  /// **'Exact amount'**
  String get sellExactCash;

  /// No description provided for @sellWillGoNegative.
  ///
  /// In en, this message translates to:
  /// **'Note: Stock will go below 0, but the sale will still be saved.'**
  String get sellWillGoNegative;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTitle;

  /// No description provided for @reportToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get reportToday;

  /// No description provided for @reportThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get reportThisWeek;

  /// No description provided for @reportThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get reportThisMonth;

  /// No description provided for @reportCustomDates.
  ///
  /// In en, this message translates to:
  /// **'Custom Dates'**
  String get reportCustomDates;

  /// No description provided for @reportTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get reportTotalSales;

  /// No description provided for @reportItemsSold.
  ///
  /// In en, this message translates to:
  /// **'Items Sold'**
  String get reportItemsSold;

  /// No description provided for @reportEstimatedProfit.
  ///
  /// In en, this message translates to:
  /// **'Estimated Profit'**
  String get reportEstimatedProfit;

  /// No description provided for @reportProfitNote.
  ///
  /// In en, this message translates to:
  /// **'Counted only from {costed} of {total} sold items that have a cost price.'**
  String reportProfitNote(int costed, int total);

  /// No description provided for @reportProfitNone.
  ///
  /// In en, this message translates to:
  /// **'Add cost prices to your items to see estimated profit.'**
  String get reportProfitNone;

  /// No description provided for @reportBestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best Sellers'**
  String get reportBestSellers;

  /// No description provided for @reportLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get reportLowStock;

  /// No description provided for @reportSalesHistory.
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get reportSalesHistory;

  /// No description provided for @reportExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get reportExportCsv;

  /// No description provided for @reportVoidSale.
  ///
  /// In en, this message translates to:
  /// **'Void Sale'**
  String get reportVoidSale;

  /// No description provided for @reportVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get reportVoided;

  /// No description provided for @reportVoidConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this sale?'**
  String get reportVoidConfirmTitle;

  /// No description provided for @reportVoidConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This sale will be marked voided and all items will be returned to stock.'**
  String get reportVoidConfirmBody;

  /// No description provided for @reportNoSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period'**
  String get reportNoSalesTitle;

  /// No description provided for @reportNoSalesMessage.
  ///
  /// In en, this message translates to:
  /// **'Sales you record will appear here.'**
  String get reportNoSalesMessage;

  /// No description provided for @reportNoBestSellers.
  ///
  /// In en, this message translates to:
  /// **'No best sellers yet for this period.'**
  String get reportNoBestSellers;

  /// No description provided for @reportAllStockHealthy.
  ///
  /// In en, this message translates to:
  /// **'All items have enough stock.'**
  String get reportAllStockHealthy;

  /// No description provided for @reportSaleDetails.
  ///
  /// In en, this message translates to:
  /// **'Sale Details'**
  String get reportSaleDetails;

  /// No description provided for @reportStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reportStatusActive;

  /// No description provided for @reportSoldSummary.
  ///
  /// In en, this message translates to:
  /// **'{units} sold · {amount}'**
  String reportSoldSummary(int units, String amount);

  /// No description provided for @reportCsvSaved.
  ///
  /// In en, this message translates to:
  /// **'CSV saved to {path}'**
  String reportCsvSaved(String path);

  /// No description provided for @reportCsvEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no sales in this period to export.'**
  String get reportCsvEmpty;

  /// No description provided for @reportSaleVoidedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sale voided and stock returned.'**
  String get reportSaleVoidedMessage;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsStoreSection.
  ///
  /// In en, this message translates to:
  /// **'Store & Language'**
  String get settingsStoreSection;

  /// No description provided for @settingsStoreName.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get settingsStoreName;

  /// No description provided for @settingsStoreNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Ate Nena\'s Store'**
  String get settingsStoreNameHint;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsDisplaySection.
  ///
  /// In en, this message translates to:
  /// **'Display Options'**
  String get settingsDisplaySection;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @settingsTextSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsTextSizeSmall;

  /// No description provided for @settingsTextSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get settingsTextSizeMedium;

  /// No description provided for @settingsTextSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsTextSizeLarge;

  /// No description provided for @settingsTextSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get settingsTextSizeExtraLarge;

  /// No description provided for @settingsItemView.
  ///
  /// In en, this message translates to:
  /// **'Item view'**
  String get settingsItemView;

  /// No description provided for @settingsViewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get settingsViewGrid;

  /// No description provided for @settingsViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get settingsViewList;

  /// No description provided for @settingsItemSize.
  ///
  /// In en, this message translates to:
  /// **'Item size'**
  String get settingsItemSize;

  /// No description provided for @settingsSalePanelSide.
  ///
  /// In en, this message translates to:
  /// **'Sale panel side (tablet & desktop)'**
  String get settingsSalePanelSide;

  /// No description provided for @settingsSideLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get settingsSideLeft;

  /// No description provided for @settingsSideRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get settingsSideRight;

  /// No description provided for @settingsLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsLivePreview;

  /// No description provided for @settingsResetDisplay.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settingsResetDisplay;

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupSection;

  /// No description provided for @settingsBackupReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder: Back up your store regularly so you never lose your records.'**
  String get settingsBackupReminder;

  /// No description provided for @settingsLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsLastBackup(String date);

  /// No description provided for @settingsNeverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'No backup created yet.'**
  String get settingsNeverBackedUp;

  /// No description provided for @settingsBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get settingsBackupNow;

  /// No description provided for @settingsRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get settingsRestoreBackup;

  /// No description provided for @settingsRestoreHelperBlocked.
  ///
  /// In en, this message translates to:
  /// **'Restore can only be done on the Main Phone. Restore there and this device will sync fresh automatically.'**
  String get settingsRestoreHelperBlocked;

  /// No description provided for @settingsDeviceName.
  ///
  /// In en, this message translates to:
  /// **'This device\'s name'**
  String get settingsDeviceName;

  /// No description provided for @settingsStoreSaved.
  ///
  /// In en, this message translates to:
  /// **'Store name saved.'**
  String get settingsStoreSaved;

  /// No description provided for @settingsDisplayResetDone.
  ///
  /// In en, this message translates to:
  /// **'Display options reset to default.'**
  String get settingsDisplayResetDone;

  /// No description provided for @settingsBackupOverdue.
  ///
  /// In en, this message translates to:
  /// **'It has been more than {days} days since your last backup. Please back up now.'**
  String settingsBackupOverdue(int days);

  /// No description provided for @settingsBackupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to {path}'**
  String settingsBackupCreated(String path);

  /// No description provided for @settingsRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get settingsRestoreConfirmTitle;

  /// No description provided for @settingsRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will replace your current items, sales, photos, and settings with the backup from {date} ({items} items, {sales} sales). Connected family devices will sync fresh automatically.'**
  String settingsRestoreConfirmBody(String date, int items, int sales);

  /// No description provided for @settingsRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get settingsRestoreSuccess;

  /// No description provided for @settingsRestoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'That file is not a valid Sari-Sari Tracker backup.'**
  String get settingsRestoreInvalid;

  /// No description provided for @settingsPreviewItemName.
  ///
  /// In en, this message translates to:
  /// **'3-in-1 Coffee'**
  String get settingsPreviewItemName;

  /// No description provided for @settingsPreviewStock.
  ///
  /// In en, this message translates to:
  /// **'18 pcs left'**
  String get settingsPreviewStock;

  /// No description provided for @settingsTextScalePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String settingsTextScalePercent(int percent);

  /// No description provided for @syncSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Sync (Family Devices)'**
  String get syncSectionTitle;

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// No description provided for @syncStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync ({count})'**
  String syncStatusWaiting(int count);

  /// No description provided for @syncStatusNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get syncStatusNotConnected;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @syncRoleStandalone.
  ///
  /// In en, this message translates to:
  /// **'This device only'**
  String get syncRoleStandalone;

  /// No description provided for @syncRoleMain.
  ///
  /// In en, this message translates to:
  /// **'Main Phone (Store Records)'**
  String get syncRoleMain;

  /// No description provided for @syncRoleHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper Device'**
  String get syncRoleHelper;

  /// No description provided for @syncAllowTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow this phone?'**
  String get syncAllowTitle;

  /// No description provided for @syncAllowBody.
  ///
  /// In en, this message translates to:
  /// **'\"{deviceName}\" wants to connect to your store on this Wi-Fi.'**
  String syncAllowBody(String deviceName);

  /// No description provided for @syncAllowAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get syncAllowAction;

  /// No description provided for @syncDenyAction.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get syncDenyAction;

  /// No description provided for @syncRemoveDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get syncRemoveDevice;

  /// No description provided for @syncAdvancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get syncAdvancedTitle;

  /// No description provided for @syncManualAddress.
  ///
  /// In en, this message translates to:
  /// **'Main Phone address (IP:port)'**
  String get syncManualAddress;

  /// No description provided for @syncKeyMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Different Main Phone detected'**
  String get syncKeyMismatchTitle;

  /// No description provided for @syncKeyMismatchBody.
  ///
  /// In en, this message translates to:
  /// **'The device at this address does not match your saved Main Phone. Only reconnect if you changed your Main Phone.'**
  String get syncKeyMismatchBody;

  /// No description provided for @syncReconnectNewMain.
  ///
  /// In en, this message translates to:
  /// **'Reconnect to new Main Phone'**
  String get syncReconnectNewMain;

  /// No description provided for @syncRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how this device works on your home or store Wi-Fi (no internet needed).'**
  String get syncRoleDescription;

  /// No description provided for @syncMainPhoneRunning.
  ///
  /// In en, this message translates to:
  /// **'Main Phone sync is active on this Wi-Fi.'**
  String get syncMainPhoneRunning;

  /// No description provided for @syncMainPhoneAddress.
  ///
  /// In en, this message translates to:
  /// **'Address for Advanced setup: {address}'**
  String syncMainPhoneAddress(String address);

  /// No description provided for @syncPairedDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Allowed family devices'**
  String get syncPairedDevicesTitle;

  /// No description provided for @syncNoPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'No family devices connected yet.'**
  String get syncNoPairedDevices;

  /// No description provided for @syncSearchingMain.
  ///
  /// In en, this message translates to:
  /// **'Looking for Main Phone on this Wi-Fi...'**
  String get syncSearchingMain;

  /// No description provided for @syncConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get syncConnectAction;

  /// No description provided for @syncPendingApprovalStatus.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Main Phone to tap Allow...'**
  String get syncPendingApprovalStatus;

  /// No description provided for @syncRejectedStatus.
  ///
  /// In en, this message translates to:
  /// **'This device was denied or removed by the Main Phone.'**
  String get syncRejectedStatus;

  /// No description provided for @syncInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter an address like 192.168.1.10:45821'**
  String get syncInvalidAddress;

  /// No description provided for @syncForegroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Sari-Sari Store Sync Active'**
  String get syncForegroundTitle;

  /// No description provided for @syncForegroundBody.
  ///
  /// In en, this message translates to:
  /// **'Ready for family phones on this Wi-Fi.'**
  String get syncForegroundBody;

  /// No description provided for @errorRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in.'**
  String get errorRequiredField;

  /// No description provided for @errorInvalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid price.'**
  String get errorInvalidPrice;

  /// No description provided for @errorInvalidWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a whole number.'**
  String get errorInvalidWholeNumber;

  /// No description provided for @errorPackSizeTooSmall.
  ///
  /// In en, this message translates to:
  /// **'A pack must have at least 2 pieces.'**
  String get errorPackSizeTooSmall;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ceb', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ceb':
      return AppLocalizationsCeb();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
