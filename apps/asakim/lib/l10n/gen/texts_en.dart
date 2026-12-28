// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get about => 'About';

  @override
  String get acceptTerms => 'I accept the terms of use and the privacy policy.';

  @override
  String get accountDeleted => 'Your account is deleted.';

  @override
  String get adapt => 'Adapt';

  @override
  String adaptThis(String name) {
    return 'Adapt $name';
  }

  @override
  String get add => 'Add';

  @override
  String get addBusiness => 'Add a business';

  @override
  String get addField => 'Add a field';

  @override
  String get addMaterial => 'Add this material';

  @override
  String get addNote => 'Add a note';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get addStage => 'Add a stage';

  @override
  String get adminActive => 'Active in the last 7 days';

  @override
  String get adminAi => 'AI requests this month';

  @override
  String get adminBusinesses => 'Saved businesses';

  @override
  String get adminMembers => 'Invited members';

  @override
  String get adminMoves => 'Saved gestures';

  @override
  String get adminNew => 'New in the last 30 days';

  @override
  String get adminPeople => 'People';

  @override
  String get adminSub => 'Counts only, never what ledgers contain';

  @override
  String get administration => 'Administration';

  @override
  String get advanceNow => 'Advance received';

  @override
  String advisedPrice(String money) {
    return 'Suggested price: $money.';
  }

  @override
  String get after => 'Next';

  @override
  String get agendaEmpty => 'Nothing to do. Dated orders, deliveries and appointments show up here.';

  @override
  String get agreedPrice => 'Agreed price';

  @override
  String get aiFailed => 'Automatic reading did not work. Fill it in with the buttons.';

  @override
  String get all => 'All';

  @override
  String get allContacts => 'Contacts';

  @override
  String get almostOut => 'almost out';

  @override
  String get alwaysThere => 'Always there';

  @override
  String get amount => 'Amount';

  @override
  String andMore(int n) {
    return 'and $n more';
  }

  @override
  String answerBest(String name, String money) {
    return '$name: $money earned';
  }

  @override
  String answerCash(String money) {
    return 'You have $money';
  }

  @override
  String answerDrawn(String money) {
    return 'You took $money for yourself';
  }

  @override
  String answerGain(String money) {
    return 'You earned $money';
  }

  @override
  String answerLost(String money) {
    return 'You lost $money';
  }

  @override
  String get answerNone => 'No earnings to compare yet.';

  @override
  String answerOwe(String money) {
    return 'You owe $money';
  }

  @override
  String answerOwed(String money) {
    return 'You are owed $money';
  }

  @override
  String answerSold(String money) {
    return 'You sold for $money';
  }

  @override
  String answerSoldQty(String money, String qty) {
    return 'You sold $qty for $money';
  }

  @override
  String answerSpent(String money) {
    return 'You spent $money';
  }

  @override
  String answerStock(String qty) {
    return 'You have $qty left';
  }

  @override
  String answerStockValue(String money) {
    return 'Your stock is worth $money';
  }

  @override
  String get archive => 'Archive';

  @override
  String archiveAsk(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveBody =>
      'The business leaves the home screen. Nothing is erased, and you can bring it back from “Me”.';

  @override
  String get archiveBusiness => 'Archive this business';

  @override
  String get archived => 'Business archived.';

  @override
  String get archivedOne => 'Archived';

  @override
  String get asOfToday => 'today';

  @override
  String get back => 'Back';

  @override
  String get backup => 'Save to a file';

  @override
  String get backupHint => 'Your whole ledger, to keep where you like';

  @override
  String get badCode => 'This code is wrong or has expired.';

  @override
  String get badEmail => 'Write an address like name@example.com.';

  @override
  String get badInvite => 'This code is wrong or already used.';

  @override
  String get badLogin => 'Wrong address or password.';

  @override
  String get before => 'Previous';

  @override
  String betterThan(String money) {
    return '$money more than the period before.';
  }

  @override
  String get betweenBusinesses => 'Between your businesses';

  @override
  String get boughtForIt => 'Bought for this work';

  @override
  String get box => 'Money box';

  @override
  String get boxHint => 'Savings group, market drawer…';

  @override
  String get boxUsed => 'This box has been used: it cannot be deleted.';

  @override
  String get bringBack => 'Bring back';

  @override
  String get business => 'Business';

  @override
  String get businessEmpty =>
      'Nothing this month. Write a sale or an expense and you will see here what you earn.';

  @override
  String get businessName => 'Name of the business';

  @override
  String businessOf(int i, int n) {
    return 'Business $i of $n';
  }

  @override
  String businessReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Your businesses are ready.',
      one: 'Your business is ready.',
    );
    return '$_temp0';
  }

  @override
  String get byBusiness => 'By business';

  @override
  String get call => 'Call';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelBody => 'It moves to “Finished”. You can open it again.';

  @override
  String cancelKeeps(String money) {
    return '$money was already received and stays in your box. Write a refund if you give it back.';
  }

  @override
  String get change => 'Change';

  @override
  String get changeLater => 'Everything can be changed later without losing anything.';

  @override
  String get changeOnSheet => 'Corrected on its sheet';

  @override
  String get changePassword => 'Change the password';

  @override
  String get changed => 'Corrected.';

  @override
  String get checkThis => 'Check before writing';

  @override
  String get chooseCode => 'Choose a code';

  @override
  String get chooseOne => 'Choose at least one business';

  @override
  String get codeForgot => 'Remember it well: nobody can give it back to you.';

  @override
  String get codeForgotHelp => 'Forgot the code? Reinstall the app, then sign in to your account.';

  @override
  String get codeReceived => 'Code received';

  @override
  String get codesDiffer => 'The two codes are different. Start again.';

  @override
  String collectedDone(String money) {
    return '$money received.';
  }

  @override
  String get contactOwes => 'There is still a debt with this person. Settle it before deleting.';

  @override
  String get contactUs => 'Write to us';

  @override
  String get contacts => 'Customers and suppliers';

  @override
  String contactsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n contacts',
      one: '1 contact',
      zero: 'No contacts',
    );
    return '$_temp0';
  }

  @override
  String get contactsEmpty => 'People you name in a sale or a purchase show up here.';

  @override
  String continueWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Continue with $n businesses',
      one: 'Continue with 1 business',
    );
    return '$_temp0';
  }

  @override
  String get correct => 'Correct';

  @override
  String get costHint => 'To know what you really earn. You can leave it empty.';

  @override
  String get costService => 'What it costs you each time';

  @override
  String get costUnit => 'What one costs you';

  @override
  String countedHint(String value) {
    return 'According to your ledger: $value';
  }

  @override
  String get countedItems => 'How many did you count?';

  @override
  String get countedMoney => 'How much did you count?';

  @override
  String get createAccount => 'Create my account';

  @override
  String get createAccountSub => 'Your ledger is saved and follows you if you change phones.';

  @override
  String get createBusiness => 'Create this business';

  @override
  String get createSection => 'Create the section';

  @override
  String get currency => 'Currency';

  @override
  String get currencyWarning => 'Amounts are not converted: 500 stays 500 in the new currency.';

  @override
  String get customer => 'Customer';

  @override
  String get day => 'Day';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountBody =>
      'Your account and your ledger will be erased from the server and from this phone. Members you invited will lose access. This cannot be undone. Save to a file first if you want to keep your numbers.';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleted => 'Deleted.';

  @override
  String get describeHint => 'I sell juice and I sew dresses';

  @override
  String get describeLabel => 'Say what you do';

  @override
  String get describeNotFound => 'I did not recognise your trade. Touch the closest one, or “Other”.';

  @override
  String drawnDone(String money) {
    return '$money taken for yourself.';
  }

  @override
  String get dueOn => 'Due on';

  @override
  String get dueWhen => 'Paid when?';

  @override
  String get eachCarries => 'Its share of expenses';

  @override
  String get eachCosts => 'What it costs you';

  @override
  String earnEach(String money) {
    return 'You earn $money on each one.';
  }

  @override
  String get earned => 'Earned';

  @override
  String earnedIn(String month) {
    return 'Earned in $month';
  }

  @override
  String get edit => 'Edit';

  @override
  String get editField => 'Edit the field';

  @override
  String get editStage => 'Edit the stage';

  @override
  String get email => 'Email address';

  @override
  String get emailTaken => 'An account already exists with this address. Sign in.';

  @override
  String get enterCode => 'Your code';

  @override
  String get expenses => 'Expenses';

  @override
  String get exportThis => 'Send to a spreadsheet';

  @override
  String extraWas(String money) {
    return 'You found $money more than expected.';
  }

  @override
  String get fieldKind => 'What kind of answer?';

  @override
  String get fieldName => 'Name of the field';

  @override
  String get fieldNameHint => 'Waist, shoe size, flavour…';

  @override
  String get fieldOptions => 'The possible choices';

  @override
  String get fieldOptionsHint => 'Small, Medium, Large';

  @override
  String get fieldRemoved => 'Field removed. What was filled in is kept.';

  @override
  String get fieldUnit => 'Unit (optional)';

  @override
  String get fieldUnitHint => 'cm, kg, litres…';

  @override
  String get fields => 'Fields';

  @override
  String get fieldsAndSteps => 'Fields and stages';

  @override
  String get fieldsEmpty => 'No field added. Add anything else you want to remember.';

  @override
  String get fieldsOnly => 'Fields';

  @override
  String get fillThis => 'This answer is missing.';

  @override
  String get finished => 'Finished';

  @override
  String get firstItem => 'Your first item';

  @override
  String get firstItemHint => 'Optional. You can do it later.';

  @override
  String get firstRented => 'What you rent out';

  @override
  String get firstSub => 'Choose one or more businesses.';

  @override
  String get firstTitle => 'What do you do for a living?';

  @override
  String get forMaking => 'To make things';

  @override
  String get forStock => 'To resell';

  @override
  String get forWhom => 'For whom';

  @override
  String get forgot => 'Forgot password';

  @override
  String get forgotSub => 'We will send you a code by email.';

  @override
  String get found => 'Found when counting';

  @override
  String get fourFigures => 'Four figures';

  @override
  String freeOut(String free, String out) {
    return '$free available, $out out';
  }

  @override
  String fromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String get ftChoice => 'Choice';

  @override
  String get ftContact => 'Person';

  @override
  String get ftDate => 'Date';

  @override
  String get ftLong => 'Long text';

  @override
  String get ftMoney => 'Amount';

  @override
  String get ftNumber => 'Number';

  @override
  String get ftText => 'Text';

  @override
  String get ftTime => 'Time';

  @override
  String get ftYesNo => 'Yes or no';

  @override
  String get gBuy => 'I bought';

  @override
  String get gBuyHint => 'Goods or material';

  @override
  String get gCollect => 'I was paid';

  @override
  String get gCollectHint => 'A debt or an advance';

  @override
  String get gCountBox => 'Count my money';

  @override
  String get gCountBoxHint => 'Correct it when the money does not match';

  @override
  String get gCountItem => 'Count my stock';

  @override
  String get gCountItemHint => 'Correct what is really left';

  @override
  String get gDraw => 'I took for myself';

  @override
  String get gDrawHint => 'Home, school, food';

  @override
  String get gExpense => 'I spent';

  @override
  String get gExpenseHint => 'Transport, rent, power';

  @override
  String get gMake => 'I made';

  @override
  String get gMakeHint => 'Add what you prepared to the stock';

  @override
  String get gOpenDebt => 'An old debt';

  @override
  String get gOpenDebtHint => 'From before this ledger';

  @override
  String get gOrder => 'An order';

  @override
  String get gPay => 'I paid back';

  @override
  String get gPayHint => 'A supplier, a debt';

  @override
  String get gPut => 'I put money in';

  @override
  String get gPutHint => 'From my pocket into my businesses';

  @override
  String get gSell => 'I sold';

  @override
  String get gSellHint => 'An item, a service, an order';

  @override
  String get gTransfer => 'I moved money';

  @override
  String get gTransferHint => 'From one box or business to another';

  @override
  String get gesture => 'Gesture';

  @override
  String gestureOf(int i, int n) {
    return 'Gesture $i of $n';
  }

  @override
  String get givesQty => 'How many pieces does it give?';

  @override
  String get gone => 'Not found';

  @override
  String get goneBody => 'This item was deleted.';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get haveCode => 'I received an invitation code';

  @override
  String get heOwesYou => 'Owes you';

  @override
  String get hello => 'Hello';

  @override
  String helloName(String name) {
    return 'Hello $name';
  }

  @override
  String get helps => 'To help which business?';

  @override
  String get hidden => 'Hidden';

  @override
  String get hide => 'Hide';

  @override
  String get hidePassword => 'Hide the password';

  @override
  String get history => 'History';

  @override
  String get howManyNow => 'How many do you have now?';

  @override
  String get howManyStart => 'How many did you have at the start?';

  @override
  String get howManyStartHint => 'To correct what is left, use “Count my stock” instead.';

  @override
  String get howMuch => 'How much?';

  @override
  String get howYouWork => 'How do you work?';

  @override
  String iBelow(String name) {
    return '$name sells at a loss';
  }

  @override
  String iBelowBody(String price, String cost) {
    return 'You sell it for $price and it costs you $cost.';
  }

  @override
  String iBest(String name) {
    return '$name brings in the most';
  }

  @override
  String iBestBody(String money) {
    return '$money earned this month.';
  }

  @override
  String get iDraws => 'You take more than you earn';

  @override
  String iDrawsBody(String drawn, String gain) {
    return 'This month: $drawn taken for yourself, $gain earned.';
  }

  @override
  String iLosing(String name) {
    return '$name is losing money';
  }

  @override
  String iLosingBody(String money) {
    return '$money lost this month.';
  }

  @override
  String iLow(String name, String qty) {
    return '$name: $qty left';
  }

  @override
  String iOverdue(String name, String money) {
    return '$name owes you $money';
  }

  @override
  String get iOweThem => 'I owe them';

  @override
  String iNoCost(String item) {
    return 'What does $item cost you?';
  }

  @override
  String get iNoCostBody => 'Without it, your earnings look bigger than they are.';

  @override
  String outOnly(String out) {
    return '$out out';
  }

  @override
  String get icon => 'Icon';

  @override
  String inAll(String money) {
    return '$money in all';
  }

  @override
  String get inProgress => 'In progress';

  @override
  String get inviteHow =>
      'The person opens Asakim, creates an account, then enters this code in “Team”. It works once and expires in 7 days.';

  @override
  String inviteMessage(String code, String url) {
    return 'Join me on Asakim. Open $url, create your account, then go to Me, Team and enter this code: $code';
  }

  @override
  String get inviteSomeone => 'Invite someone';

  @override
  String get isSupplier => 'This is a supplier';

  @override
  String get itCost => 'What it cost you';

  @override
  String get itemDeleted => 'Item deleted. Your past gestures stay correct.';

  @override
  String get itemName => 'Name of the item';

  @override
  String get itemNature => 'What is it?';

  @override
  String get items => 'Items';

  @override
  String get itemsEmpty => 'Add what you sell to write a sale in two touches.';

  @override
  String get itsName => 'Its name';

  @override
  String get itsOrder => 'This is an order';

  @override
  String get itsOrderHint => 'To do and hand over later';

  @override
  String get join => 'Join';

  @override
  String get joined => 'Done. You can write in the shared business.';

  @override
  String get journalEmpty => 'What you write shows up here, day by day.';

  @override
  String get keepSafe => 'Your ledger is only on this phone';

  @override
  String get keepSafeBody => 'With an account, you get it back if you lose or change your phone.';

  @override
  String get kind => 'Type';

  @override
  String get language => 'Language';

  @override
  String get lastWritten => 'Latest gestures';

  @override
  String get late => 'Late';

  @override
  String lateSince(String day) {
    return 'late since: $day';
  }

  @override
  String leftAmount(String money) {
    return '$money is left to pay.';
  }

  @override
  String get leftNow => 'Left';

  @override
  String leftQty(String qty) {
    return '$qty left';
  }

  @override
  String leftShort(String money) {
    return '$money left';
  }

  @override
  String get leftToPay => 'Left to pay';

  @override
  String leftToReceive(String money) {
    return 'Left to receive: $money';
  }

  @override
  String get legalNotice => 'Legal notice';

  @override
  String get less => 'Less';

  @override
  String get lessDetails => 'Fewer details';

  @override
  String get lessGestures => 'Fewer gestures';

  @override
  String get linked => 'Linked to this work';

  @override
  String get loading => 'Loading…';

  @override
  String get lockCode => 'Lock code';

  @override
  String get lockHint => 'Asked when opening';

  @override
  String logFor(String name) {
    return 'Write for $name';
  }

  @override
  String get logHint => 'I sold 3 juices to Yawa';

  @override
  String get logLost => 'I did not understand. Try “I sold 3 juices 1500”, or touch a gesture.';

  @override
  String get logSay => 'Say what you just did';

  @override
  String get logTitle => 'What did you just do?';

  @override
  String get losesMoney => 'Losing money';

  @override
  String get lost => 'Lost when counting';

  @override
  String get madeCost => 'What you paid for it (optional)';

  @override
  String get madeCostHint => 'Only if you have not already written it as a purchase.';

  @override
  String get makeCode => 'Make the code';

  @override
  String get manage => 'Manage';

  @override
  String get material => 'Material';

  @override
  String get materialCost => 'Expected material cost';

  @override
  String get materialUnitCost => 'Price of one unit';

  @override
  String get micFailed => 'The microphone did not work. Type your sentence.';

  @override
  String get micRefused => 'Allow the microphone in the phone settings to speak.';

  @override
  String missingWas(String money) {
    return '$money was missing.';
  }

  @override
  String get money => 'Money';

  @override
  String get moneyIn => 'Money in';

  @override
  String get moneyOf => 'Money of which business? (optional)';

  @override
  String get moneyOfHint => 'Choose this when one business helps another: Asakim remembers who owes whom.';

  @override
  String get moneyOut => 'Money out';

  @override
  String get moneyYouHave => 'Your money';

  @override
  String get month => 'Month';

  @override
  String get more => 'More';

  @override
  String get moreDetails => 'More details';

  @override
  String get moreGestures => 'Other gestures';

  @override
  String get moveUp => 'Move up';

  @override
  String get name => 'Name';

  @override
  String get nameAndIcon => 'Name and icon';

  @override
  String get nameFieldsSteps => 'Name, fields and stages';

  @override
  String get nameMany => 'Plural';

  @override
  String get nameMissing => 'Write a name.';

  @override
  String get nameOne => 'Singular';

  @override
  String get natureMaterial => 'A material';

  @override
  String get natureProduct => 'A product';

  @override
  String get natureService => 'A service';

  @override
  String get needAmount => 'Write the amount.';

  @override
  String get needBusiness => 'Choose a business.';

  @override
  String get needItem => 'Choose an item.';

  @override
  String get needOptions => 'Write at least two choices, separated by a comma.';

  @override
  String get needOtherBox => 'Choose another box, or the business to help.';

  @override
  String get needPassword => 'Write your password.';

  @override
  String get needTerms => 'Tick this box to create your account.';

  @override
  String get needTitle => 'Say in a few words what it is.';

  @override
  String get needWho => 'Write the name of the person.';

  @override
  String get neverUnder => 'Never go under';

  @override
  String get newBox => 'New money box';

  @override
  String get newBusinessSub => 'Your contacts and money boxes work for it too.';

  @override
  String get newBusinessTitle => 'What new business?';

  @override
  String get newContact => 'New contact';

  @override
  String get newItem => 'New item';

  @override
  String get newMaterial => 'New material';

  @override
  String get newMaterialHint => 'Sugar, shea butter, fabric…';

  @override
  String get newPassword => 'New password';

  @override
  String get newSection => 'New section';

  @override
  String get next => 'Continue';

  @override
  String nextBusiness(String name) {
    return 'Next: $name';
  }

  @override
  String get nextWork => 'Next work';

  @override
  String get noAccount => 'Create an account';

  @override
  String get noDate => 'No date';

  @override
  String get nobodyOwes => 'Nobody owes you money.';

  @override
  String get notNow => 'Not now';

  @override
  String get notSignedIn => 'No account';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'What you want to remember';

  @override
  String get noteLabel => 'Note';

  @override
  String get notesPhotos => 'Notes and photos';

  @override
  String get nothingBetween => 'Nothing to settle between you.';

  @override
  String get nothingFound => 'Nothing found.';

  @override
  String get nothingHere => 'Nothing here.';

  @override
  String get nothingReceived => 'Nothing received for now';

  @override
  String get nothingToLink => 'Nothing to link for now.';

  @override
  String get nothingYet => 'Nothing written';

  @override
  String offerTitle(String module, String name) {
    return 'Add “$module” to $name?';
  }

  @override
  String get offline => 'No network. Try again when it is back.';

  @override
  String get oldDebt => 'Write an old debt';

  @override
  String get oldDebtHint => 'Someone owed you, or you owed, before this ledger';

  @override
  String get onCredit => 'On credit';

  @override
  String get openAsakim => 'Open my ledger';

  @override
  String get openingHint => 'What was in it on the first day.';

  @override
  String get openingMoney => 'Money at the start';

  @override
  String get orTouch => 'Or touch what you do';

  @override
  String get orderWritten => 'Order written.';

  @override
  String get otherItem => 'Other';

  @override
  String get outNow => 'Rented out';

  @override
  String ownedBy(String name) {
    return 'With $name';
  }

  @override
  String get owedToYou => 'Owed to you';

  @override
  String get owesShort => 'owes you';

  @override
  String owesTo(String from, String to) {
    return '$from owes $to';
  }

  @override
  String owesYou(String money) {
    return 'Owes you $money.';
  }

  @override
  String get paid => 'Paid';

  @override
  String get paidHow => 'Paid?';

  @override
  String get paidNow => 'Paid right away';

  @override
  String get paidPart => 'In part';

  @override
  String get partner => 'Partner';

  @override
  String get partnerCan => 'Sees everything in these businesses: sales, costs, expenses and earnings.';

  @override
  String get password => 'Password';

  @override
  String get passwordAgain => 'The same, once more';

  @override
  String get passwordHint => 'At least 8 characters.';

  @override
  String get passwordsDiffer => 'The two passwords are different.';

  @override
  String get payLater => 'To pay later';

  @override
  String get person => 'Person';

  @override
  String get personName => 'Their name';

  @override
  String get phone => 'Phone';

  @override
  String get phoneHint => 'With the country code, for WhatsApp: +233…';

  @override
  String get photo => 'Photo';

  @override
  String get pickDay => 'Other day';

  @override
  String get pickPhoto => 'Choose a photo';

  @override
  String get pickTime => 'Choose the time';

  @override
  String get pin => 'Keep on the home screen';

  @override
  String get pinHint => 'To sell it in two touches';

  @override
  String get planDelivery => 'Plan the delivery';

  @override
  String get price => 'Price';

  @override
  String get priceNeeded => 'The price you need';

  @override
  String get privacy => 'Privacy';

  @override
  String promised(String day) {
    return 'promised for: $day';
  }

  @override
  String get receiptLost =>
      'I could not read this receipt. Take the photo again from closer, or fill it in with the buttons.';

  @override
  String get receiptOffline => 'Reading a receipt needs a network.';

  @override
  String get receiptPhoto => 'Photograph a receipt';

  @override
  String get receiptPick => 'Choose an image';

  @override
  String get receive => 'Receive a payment';

  @override
  String receiveLeft(String money) {
    return 'Receive $money';
  }

  @override
  String get received => 'Already received';

  @override
  String receivedAmount(String money) {
    return 'Write $money received';
  }

  @override
  String get recipe => 'Recipe';

  @override
  String get recipeEmpty => 'Say what it takes to make it: the material leaves the stock by itself.';

  @override
  String recipeOf(String name) {
    return 'Recipe of $name';
  }

  @override
  String get recipeUses => 'It takes';

  @override
  String get remind => 'Remind';

  @override
  String remindMessage(String name, String money) {
    return 'Hello $name, a small reminder about the $money left to pay. Thank you!';
  }

  @override
  String get remindWhatsApp => 'Remind on WhatsApp';

  @override
  String get remove => 'Remove';

  @override
  String removeAsk(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeBody => 'Their access stops right away. What they wrote stays in your ledger.';

  @override
  String get removeField => 'Remove this field';

  @override
  String get removePhoto => 'Remove the photo';

  @override
  String get reopen => 'Open again';

  @override
  String get reopened => 'Opened again.';

  @override
  String get repeatCode => 'Repeat the code';

  @override
  String get report => 'Report';

  @override
  String get reportEmpty => 'Nothing written in this period.';

  @override
  String resetSub(String email) {
    return 'If an account exists for $email, a code has just been sent.';
  }

  @override
  String get restore => 'Open a saved file';

  @override
  String get restoreAsk => 'Open this saved file?';

  @override
  String get restoreBody => 'What it contains is added to your ledger and replaces the same items.';

  @override
  String get restoreFailed => 'This file is not an Asakim backup.';

  @override
  String get restoreHint => 'From a file kept earlier';

  @override
  String restored(int n) {
    return '$n items put back in your ledger.';
  }

  @override
  String get save => 'Save';

  @override
  String saveAmount(String money) {
    return 'Save $money';
  }

  @override
  String get saveChanges => 'Save';

  @override
  String get saving => 'Saving';

  @override
  String get savings => 'Savings';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'An item, a person, an amount';

  @override
  String get searchPerson => 'A name or a number';

  @override
  String get sectionBills => 'Do people pay you for it?';

  @override
  String get sectionBillsHint => 'Adds a price, an advance and what is left to pay';

  @override
  String get sectionEmpty => 'Nothing yet. Add the first one.';

  @override
  String get sectionName => 'Name of the section';

  @override
  String get sectionNameHint => 'Classes, building sites, subscriptions…';

  @override
  String get sections => 'Sections';

  @override
  String get sectionsHint => 'Switching a section off hides it. Nothing is erased.';

  @override
  String get seeAll => 'See all';

  @override
  String seeAllCount(int n) {
    return 'See all $n';
  }

  @override
  String get seeItem => 'See the item';

  @override
  String get seeMore => 'See more';

  @override
  String get seePerson => 'See the person';

  @override
  String get seePrice => 'See the price';

  @override
  String get seeWhy => 'See why';

  @override
  String get sellPrice => 'Selling price';

  @override
  String get seller => 'Seller';

  @override
  String get sellerCan => 'Writes sales and moves orders forward. Sees no costs, expenses or earnings.';

  @override
  String sellingUnder(String money) {
    return 'You sell it $money too low.';
  }

  @override
  String get sendAgain => 'Send another code';

  @override
  String get sendCode => 'Send the code';

  @override
  String get serverFailed => 'The service is not responding well. Your ledger is intact on this phone.';

  @override
  String get services => 'Services';

  @override
  String get settings => 'Settings';

  @override
  String get shareCode => 'Send the code';

  @override
  String get shareExpense => 'Share between several businesses';

  @override
  String get shareExpenseHint => 'A common rent or transport';

  @override
  String get sharedBetween => 'Between which ones?';

  @override
  String get sharedWithYou => 'Shared with you';

  @override
  String sheetMessage(String name, String title, String stage) {
    return 'Hello $name, news about “$title”: $stage.';
  }

  @override
  String get shortPassword => 'At least 8 characters.';

  @override
  String get show => 'Bring back';

  @override
  String get showPassword => 'Show the password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInSub => 'Get your ledger back.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutAsk => 'Sign out?';

  @override
  String get signOutBody => 'The ledger leaves this phone. It stays saved in your account.';

  @override
  String get signOutUnsent => 'Careful: your latest gestures are not saved yet. They will be lost.';

  @override
  String sinceDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'for $n days',
      one: 'for 1 day',
      zero: 'since today',
    );
    return '$_temp0';
  }

  @override
  String get sinceStart => 'since the start';

  @override
  String get skip => 'Skip';

  @override
  String get sold => 'Sold';

  @override
  String soldDone(String money) {
    return '$money sold.';
  }

  @override
  String soldFor(String money) {
    return '$money sold';
  }

  @override
  String soldQty(String qty) {
    return '$qty sold';
  }

  @override
  String get someone => 'Someone';

  @override
  String spentDone(String money) {
    return '$money written.';
  }

  @override
  String get stageCancel => 'Ends without a sale';

  @override
  String get stageEnd => 'End of the work';

  @override
  String get stageName => 'Name of the stage';

  @override
  String get stageNameHint => 'Fitting, drying…';

  @override
  String get stageUsed => 'Some work is at this stage.';

  @override
  String get stages => 'Stages';

  @override
  String get startLater => 'You can skip this: these amounts can be corrected in “Your money”.';

  @override
  String get startSub => 'So your numbers are right from day one.';

  @override
  String get startTitle => 'Where are you today?';

  @override
  String stillOwed(String money) {
    return 'You are still owed $money.';
  }

  @override
  String get stopTalking => 'Stop and read';

  @override
  String get supplier => 'Supplier';

  @override
  String get supplierName => 'Name of the supplier';

  @override
  String get syncBusy => 'Saving';

  @override
  String get syncOff => 'Not saved elsewhere yet';

  @override
  String get syncOffline => 'No network: everything will be saved when it is back';

  @override
  String get syncSaved => 'Everything is saved';

  @override
  String get syncWaiting => 'About to be saved';

  @override
  String get tabDebts => 'Debts';

  @override
  String get tabHome => 'Home';

  @override
  String get tabJournal => 'Journal';

  @override
  String get tabLog => 'Write';

  @override
  String get tabMe => 'Me';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String takenForMe(String money) {
    return 'You took $money for yourself.';
  }

  @override
  String get talk => 'Speak';

  @override
  String get team => 'Team';

  @override
  String get teamEmpty => 'Nobody yet. Invite someone to one business or several.';

  @override
  String get teamHint => 'Who writes in which business';

  @override
  String get teamNeedsAccount => 'To work together, everyone needs an account.';

  @override
  String get terms => 'Terms of use';

  @override
  String get theyOweMe => 'They owe me';

  @override
  String get toKnow => 'Good to know';

  @override
  String get toWhomOwe => 'Whom do you owe?';

  @override
  String get today => 'Today';

  @override
  String get todo => 'To do';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get tooMany => 'Too many tries. Wait a few minutes.';

  @override
  String get total => 'Total amount';

  @override
  String get totalPaid => 'Total price';

  @override
  String get tryAgain => 'Try again';

  @override
  String get underDetails => 'Under “More details”';

  @override
  String get understand => 'Read my sentence';

  @override
  String get undo => 'Undo';

  @override
  String get unit => 'Unit';

  @override
  String get unitHint => 'kg, bottle, pair…';

  @override
  String unpaidShort(String money) {
    return '$money unpaid';
  }

  @override
  String get voiceEmpty => 'I heard nothing. Try again closer to the microphone.';

  @override
  String get voiceOffline => 'Voice needs a network. Type your sentence or touch a gesture.';

  @override
  String waitSeconds(int n) {
    return 'Too many tries. Wait $n seconds.';
  }

  @override
  String get waiting => 'Waiting';

  @override
  String warnCash(String money) {
    return 'There is only $money in this box. You can write it anyway.';
  }

  @override
  String get warnStock => 'You are selling more than you have left. You can write it anyway.';

  @override
  String get warnUnder => 'Warn me when there are only';

  @override
  String get week => 'Week';

  @override
  String get welcomeIn => 'All good, your ledger is saved.';

  @override
  String get what => 'What';

  @override
  String get whatBought => 'What did you buy?';

  @override
  String get whatBoughtHint => 'Sugar, fabric, bottles…';

  @override
  String get whatBringsMost => 'What brings in the most';

  @override
  String get whatExpense => 'What for?';

  @override
  String get whatFor => 'What is it for?';

  @override
  String get whatForMe => 'What for?';

  @override
  String get whatItCost => 'What it cost you';

  @override
  String get whatMade => 'What did you make?';

  @override
  String get whatRole => 'What can this person do?';

  @override
  String get whatSold => 'What did you sell?';

  @override
  String get whatsAppFailed => 'WhatsApp did not open.';

  @override
  String get when => 'When';

  @override
  String get whereFrom => 'With which money?';

  @override
  String get whereGoes => 'Where does the money go?';

  @override
  String get whereItWent => 'Where the expenses went';

  @override
  String get whichBox => 'Which money box?';

  @override
  String get whichBusiness => 'For which business?';

  @override
  String get whichBusinesses => 'In which businesses?';

  @override
  String get whichItem => 'Which item?';

  @override
  String get whoIsIt => 'Who?';

  @override
  String get whoOwes => 'Who owes you?';

  @override
  String get whoOwesWhom => 'Which way?';

  @override
  String get whoPaid => 'Whom did you pay?';

  @override
  String get whoPays => 'Who paid you?';

  @override
  String worseThan(String money) {
    return '$money less than the period before.';
  }

  @override
  String get write => 'Write';

  @override
  String writeAmount(String money) {
    return 'Write $money';
  }

  @override
  String get writeWhatsApp => 'Write on WhatsApp';

  @override
  String get written => 'Written.';

  @override
  String get writtenBy => 'Written by';

  @override
  String get wrongCode => 'This is not the right code.';

  @override
  String get yes => 'Yes';

  @override
  String get yesAdd => 'Yes, add it';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get youEarn => 'You earn';

  @override
  String get youLose => 'You lose';

  @override
  String youOwe(String money) {
    return 'You owe $money.';
  }

  @override
  String get youOweHim => 'You owe';

  @override
  String get youOweNobody => 'You owe nobody money.';

  @override
  String get youOweOthers => 'You owe';

  @override
  String get yourBusinesses => 'Your businesses';

  @override
  String get yourData => 'Your data';

  @override
  String get yourName => 'Your first name';

  @override
  String get yourSection => 'Your section';

  @override
  String moneyInside(String box) {
    return 'Money: $box';
  }
}
