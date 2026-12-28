import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'texts_en.dart';
import 'texts_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Texts
/// returned by `Texts.of(context)`.
///
/// Applications need to include `Texts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Texts.localizationsDelegates,
///   supportedLocales: Texts.supportedLocales,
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
/// be consistent with the languages listed in the Texts.supportedLocales
/// property.
abstract class Texts {
  Texts(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Texts of(BuildContext context) {
    return Localizations.of<Texts>(context, Texts)!;
  }

  static const LocalizationsDelegate<Texts> delegate = _TextsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('fr')];

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @acceptTerms.
  ///
  /// In fr, this message translates to:
  /// **'J’accepte les conditions d’utilisation et la politique de confidentialité.'**
  String get acceptTerms;

  /// No description provided for @accountDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte est supprimé.'**
  String get accountDeleted;

  /// No description provided for @adapt.
  ///
  /// In fr, this message translates to:
  /// **'Adapter'**
  String get adapt;

  /// No description provided for @adaptThis.
  ///
  /// In fr, this message translates to:
  /// **'Adapter {name}'**
  String adaptThis(String name);

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @addBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une activité'**
  String get addBusiness;

  /// No description provided for @addField.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un champ'**
  String get addField;

  /// No description provided for @addMaterial.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter cette matière'**
  String get addMaterial;

  /// No description provided for @addNote.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note'**
  String get addNote;

  /// No description provided for @addPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get addPhoto;

  /// No description provided for @addStage.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une étape'**
  String get addStage;

  /// No description provided for @adminActive.
  ///
  /// In fr, this message translates to:
  /// **'Actives ces 7 derniers jours'**
  String get adminActive;

  /// No description provided for @adminAi.
  ///
  /// In fr, this message translates to:
  /// **'Demandes à l’IA ce mois'**
  String get adminAi;

  /// No description provided for @adminBusinesses.
  ///
  /// In fr, this message translates to:
  /// **'Activités sauvegardées'**
  String get adminBusinesses;

  /// No description provided for @adminMembers.
  ///
  /// In fr, this message translates to:
  /// **'Membres invités'**
  String get adminMembers;

  /// No description provided for @adminMoves.
  ///
  /// In fr, this message translates to:
  /// **'Gestes sauvegardés'**
  String get adminMoves;

  /// No description provided for @adminNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles ces 30 derniers jours'**
  String get adminNew;

  /// No description provided for @adminPeople.
  ///
  /// In fr, this message translates to:
  /// **'Personnes'**
  String get adminPeople;

  /// No description provided for @adminSub.
  ///
  /// In fr, this message translates to:
  /// **'Des nombres seulement, jamais le contenu des carnets'**
  String get adminSub;

  /// No description provided for @administration.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get administration;

  /// No description provided for @advanceNow.
  ///
  /// In fr, this message translates to:
  /// **'Avance reçue'**
  String get advanceNow;

  /// No description provided for @advisedPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix conseillé : {money}.'**
  String advisedPrice(String money);

  /// No description provided for @after.
  ///
  /// In fr, this message translates to:
  /// **'Après'**
  String get after;

  /// No description provided for @agendaEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à faire. Les commandes, livraisons et rendez-vous datés arrivent ici.'**
  String get agendaEmpty;

  /// No description provided for @agreedPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix convenu'**
  String get agreedPrice;

  /// No description provided for @aiFailed.
  ///
  /// In fr, this message translates to:
  /// **'La lecture automatique n’a pas marché. Remplis avec les boutons.'**
  String get aiFailed;

  /// No description provided for @all.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get all;

  /// No description provided for @allContacts.
  ///
  /// In fr, this message translates to:
  /// **'Contacts'**
  String get allContacts;

  /// No description provided for @almostOut.
  ///
  /// In fr, this message translates to:
  /// **'bientôt fini'**
  String get almostOut;

  /// No description provided for @alwaysThere.
  ///
  /// In fr, this message translates to:
  /// **'Toujours là'**
  String get alwaysThere;

  /// No description provided for @amount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get amount;

  /// No description provided for @andMore.
  ///
  /// In fr, this message translates to:
  /// **'et {n} de plus'**
  String andMore(int n);

  /// No description provided for @answerBest.
  ///
  /// In fr, this message translates to:
  /// **'{name} : {money} gagnés'**
  String answerBest(String name, String money);

  /// No description provided for @answerCash.
  ///
  /// In fr, this message translates to:
  /// **'Tu as {money}'**
  String answerCash(String money);

  /// No description provided for @answerDrawn.
  ///
  /// In fr, this message translates to:
  /// **'Tu as pris {money} pour toi'**
  String answerDrawn(String money);

  /// No description provided for @answerGain.
  ///
  /// In fr, this message translates to:
  /// **'Tu as gagné {money}'**
  String answerGain(String money);

  /// No description provided for @answerLost.
  ///
  /// In fr, this message translates to:
  /// **'Tu as perdu {money}'**
  String answerLost(String money);

  /// No description provided for @answerNone.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de gain à comparer.'**
  String get answerNone;

  /// No description provided for @answerOwe.
  ///
  /// In fr, this message translates to:
  /// **'Tu dois {money}'**
  String answerOwe(String money);

  /// No description provided for @answerOwed.
  ///
  /// In fr, this message translates to:
  /// **'On te doit {money}'**
  String answerOwed(String money);

  /// No description provided for @answerSold.
  ///
  /// In fr, this message translates to:
  /// **'Tu as vendu pour {money}'**
  String answerSold(String money);

  /// No description provided for @answerSoldQty.
  ///
  /// In fr, this message translates to:
  /// **'Tu as vendu {qty} pour {money}'**
  String answerSoldQty(String money, String qty);

  /// No description provided for @answerSpent.
  ///
  /// In fr, this message translates to:
  /// **'Tu as dépensé {money}'**
  String answerSpent(String money);

  /// No description provided for @answerStock.
  ///
  /// In fr, this message translates to:
  /// **'Il t’en reste {qty}'**
  String answerStock(String qty);

  /// No description provided for @answerStockValue.
  ///
  /// In fr, this message translates to:
  /// **'Ton stock vaut {money}'**
  String answerStockValue(String money);

  /// No description provided for @archive.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get archive;

  /// No description provided for @archiveAsk.
  ///
  /// In fr, this message translates to:
  /// **'Archiver {name} ?'**
  String archiveAsk(String name);

  /// No description provided for @archiveBody.
  ///
  /// In fr, this message translates to:
  /// **'L’activité quitte l’accueil. Rien n’est effacé, et tu peux la remettre depuis « Moi ».'**
  String get archiveBody;

  /// No description provided for @archiveBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Archiver cette activité'**
  String get archiveBusiness;

  /// No description provided for @archived.
  ///
  /// In fr, this message translates to:
  /// **'Activité archivée.'**
  String get archived;

  /// No description provided for @archivedOne.
  ///
  /// In fr, this message translates to:
  /// **'Archivée'**
  String get archivedOne;

  /// No description provided for @asOfToday.
  ///
  /// In fr, this message translates to:
  /// **'aujourd’hui'**
  String get asOfToday;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @backup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder dans un fichier'**
  String get backup;

  /// No description provided for @backupHint.
  ///
  /// In fr, this message translates to:
  /// **'Tout ton carnet, à garder où tu veux'**
  String get backupHint;

  /// No description provided for @badCode.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n’est pas bon ou il a expiré.'**
  String get badCode;

  /// No description provided for @badEmail.
  ///
  /// In fr, this message translates to:
  /// **'Écris une adresse comme nom@exemple.com.'**
  String get badEmail;

  /// No description provided for @badInvite.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n’est pas bon, ou il a déjà servi.'**
  String get badInvite;

  /// No description provided for @badLogin.
  ///
  /// In fr, this message translates to:
  /// **'Adresse ou mot de passe incorrect.'**
  String get badLogin;

  /// No description provided for @before.
  ///
  /// In fr, this message translates to:
  /// **'Avant'**
  String get before;

  /// No description provided for @betterThan.
  ///
  /// In fr, this message translates to:
  /// **'{money} de plus que la période d’avant.'**
  String betterThan(String money);

  /// No description provided for @betweenBusinesses.
  ///
  /// In fr, this message translates to:
  /// **'Entre tes activités'**
  String get betweenBusinesses;

  /// No description provided for @boughtForIt.
  ///
  /// In fr, this message translates to:
  /// **'Acheté pour ce travail'**
  String get boughtForIt;

  /// No description provided for @box.
  ///
  /// In fr, this message translates to:
  /// **'Caisse'**
  String get box;

  /// No description provided for @boxHint.
  ///
  /// In fr, this message translates to:
  /// **'Tontine, tiroir du marché…'**
  String get boxHint;

  /// No description provided for @boxUsed.
  ///
  /// In fr, this message translates to:
  /// **'Cette caisse a servi : elle ne peut pas être supprimée.'**
  String get boxUsed;

  /// No description provided for @bringBack.
  ///
  /// In fr, this message translates to:
  /// **'Remettre'**
  String get bringBack;

  /// No description provided for @business.
  ///
  /// In fr, this message translates to:
  /// **'Activité'**
  String get business;

  /// No description provided for @businessEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien ce mois-ci. Note une vente ou une dépense, et tu verras ici ce que tu gagnes.'**
  String get businessEmpty;

  /// No description provided for @businessName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l’activité'**
  String get businessName;

  /// No description provided for @businessOf.
  ///
  /// In fr, this message translates to:
  /// **'Activité {i} sur {n}'**
  String businessOf(int i, int n);

  /// No description provided for @businessReady.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Ton activité est prête.} other{Tes activités sont prêtes.}}'**
  String businessReady(int n);

  /// No description provided for @byBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Par activité'**
  String get byBusiness;

  /// No description provided for @call.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get call;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @cancelBody.
  ///
  /// In fr, this message translates to:
  /// **'Elle passe dans « Terminé ». Tu pourras la rouvrir.'**
  String get cancelBody;

  /// No description provided for @cancelKeeps.
  ///
  /// In fr, this message translates to:
  /// **'{money} ont déjà été reçus et restent dans ta caisse. Note un remboursement si tu les rends.'**
  String cancelKeeps(String money);

  /// No description provided for @change.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get change;

  /// No description provided for @changeLater.
  ///
  /// In fr, this message translates to:
  /// **'Tout peut se changer plus tard, sans rien perdre.'**
  String get changeLater;

  /// No description provided for @changeOnSheet.
  ///
  /// In fr, this message translates to:
  /// **'Se corrige sur la fiche'**
  String get changeOnSheet;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePassword;

  /// No description provided for @changed.
  ///
  /// In fr, this message translates to:
  /// **'C’est corrigé.'**
  String get changed;

  /// No description provided for @checkThis.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie avant de noter'**
  String get checkThis;

  /// No description provided for @chooseCode.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un code'**
  String get chooseCode;

  /// No description provided for @chooseOne.
  ///
  /// In fr, this message translates to:
  /// **'Choisis au moins une activité'**
  String get chooseOne;

  /// No description provided for @codeForgot.
  ///
  /// In fr, this message translates to:
  /// **'Retiens-le bien : personne ne peut te le redonner.'**
  String get codeForgot;

  /// No description provided for @codeForgotHelp.
  ///
  /// In fr, this message translates to:
  /// **'Code oublié ? Réinstalle l’application, puis connecte-toi à ton compte.'**
  String get codeForgotHelp;

  /// No description provided for @codeReceived.
  ///
  /// In fr, this message translates to:
  /// **'Code reçu'**
  String get codeReceived;

  /// No description provided for @codesDiffer.
  ///
  /// In fr, this message translates to:
  /// **'Les deux codes sont différents. Recommence.'**
  String get codesDiffer;

  /// No description provided for @collectedDone.
  ///
  /// In fr, this message translates to:
  /// **'{money} reçus.'**
  String collectedDone(String money);

  /// No description provided for @contactOwes.
  ///
  /// In fr, this message translates to:
  /// **'Il reste une dette avec cette personne. Règle-la avant de supprimer.'**
  String get contactOwes;

  /// No description provided for @contactUs.
  ///
  /// In fr, this message translates to:
  /// **'Nous écrire'**
  String get contactUs;

  /// No description provided for @contacts.
  ///
  /// In fr, this message translates to:
  /// **'Clients et fournisseurs'**
  String get contacts;

  /// No description provided for @contactsCount.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucun contact} =1{1 contact} other{{n} contacts}}'**
  String contactsCount(int n);

  /// No description provided for @contactsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Les personnes que tu notes dans une vente ou un achat arrivent ici.'**
  String get contactsEmpty;

  /// No description provided for @continueWith.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Continuer avec 1 activité} other{Continuer avec {n} activités}}'**
  String continueWith(int n);

  /// No description provided for @correct.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get correct;

  /// No description provided for @costHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour savoir ce que tu gagnes vraiment. Tu peux laisser vide.'**
  String get costHint;

  /// No description provided for @costService.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu’il te coûte à chaque fois'**
  String get costService;

  /// No description provided for @costUnit.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu’un seul te coûte'**
  String get costUnit;

  /// No description provided for @countedHint.
  ///
  /// In fr, this message translates to:
  /// **'Selon ton carnet : {value}'**
  String countedHint(String value);

  /// No description provided for @countedItems.
  ///
  /// In fr, this message translates to:
  /// **'Combien en as-tu compté ?'**
  String get countedItems;

  /// No description provided for @countedMoney.
  ///
  /// In fr, this message translates to:
  /// **'Combien as-tu compté ?'**
  String get countedMoney;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createAccount;

  /// No description provided for @createAccountSub.
  ///
  /// In fr, this message translates to:
  /// **'Ton carnet est sauvegardé et te suit si tu changes de téléphone.'**
  String get createAccountSub;

  /// No description provided for @createBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Créer cette activité'**
  String get createBusiness;

  /// No description provided for @createSection.
  ///
  /// In fr, this message translates to:
  /// **'Créer la section'**
  String get createSection;

  /// No description provided for @currency.
  ///
  /// In fr, this message translates to:
  /// **'Monnaie'**
  String get currency;

  /// No description provided for @currencyWarning.
  ///
  /// In fr, this message translates to:
  /// **'Les montants ne sont pas convertis : 500 reste 500 dans la nouvelle monnaie.'**
  String get currencyWarning;

  /// No description provided for @customer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get customer;

  /// No description provided for @day.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get day;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte et ton carnet seront effacés du serveur et de ce téléphone. Les membres que tu as invités perdront l’accès. On ne peut pas revenir en arrière. Fais d’abord une sauvegarde dans un fichier si tu veux garder tes chiffres.'**
  String get deleteAccountBody;

  /// No description provided for @deleteForever.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer pour toujours'**
  String get deleteForever;

  /// No description provided for @deleted.
  ///
  /// In fr, this message translates to:
  /// **'Supprimé.'**
  String get deleted;

  /// No description provided for @describeHint.
  ///
  /// In fr, this message translates to:
  /// **'Je vends du jus et je couds des robes'**
  String get describeHint;

  /// No description provided for @describeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Dis ce que tu fais'**
  String get describeLabel;

  /// No description provided for @describeNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Je n’ai pas reconnu ton métier. Touche le plus proche, ou « Autre ».'**
  String get describeNotFound;

  /// No description provided for @drawnDone.
  ///
  /// In fr, this message translates to:
  /// **'{money} pris pour toi.'**
  String drawnDone(String money);

  /// No description provided for @dueOn.
  ///
  /// In fr, this message translates to:
  /// **'À remettre le'**
  String get dueOn;

  /// No description provided for @dueWhen.
  ///
  /// In fr, this message translates to:
  /// **'Payé quand ?'**
  String get dueWhen;

  /// No description provided for @eachCarries.
  ///
  /// In fr, this message translates to:
  /// **'Sa part des dépenses'**
  String get eachCarries;

  /// No description provided for @eachCosts.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu’il te coûte'**
  String get eachCosts;

  /// No description provided for @earnEach.
  ///
  /// In fr, this message translates to:
  /// **'Tu gagnes {money} sur chacun.'**
  String earnEach(String money);

  /// No description provided for @earned.
  ///
  /// In fr, this message translates to:
  /// **'Gagné'**
  String get earned;

  /// No description provided for @earnedIn.
  ///
  /// In fr, this message translates to:
  /// **'Gagné en {month}'**
  String earnedIn(String month);

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @editField.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le champ'**
  String get editField;

  /// No description provided for @editStage.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’étape'**
  String get editStage;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get email;

  /// No description provided for @emailTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cette adresse. Connecte-toi.'**
  String get emailTaken;

  /// No description provided for @enterCode.
  ///
  /// In fr, this message translates to:
  /// **'Ton code'**
  String get enterCode;

  /// No description provided for @expenses.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses'**
  String get expenses;

  /// No description provided for @exportThis.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer vers un tableur'**
  String get exportThis;

  /// No description provided for @extraWas.
  ///
  /// In fr, this message translates to:
  /// **'Tu as trouvé {money} de plus que prévu.'**
  String extraWas(String money);

  /// No description provided for @fieldKind.
  ///
  /// In fr, this message translates to:
  /// **'Quel genre de réponse ?'**
  String get fieldKind;

  /// No description provided for @fieldName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du champ'**
  String get fieldName;

  /// No description provided for @fieldNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Tour de taille, pointure, parfum…'**
  String get fieldNameHint;

  /// No description provided for @fieldOptions.
  ///
  /// In fr, this message translates to:
  /// **'Les choix possibles'**
  String get fieldOptions;

  /// No description provided for @fieldOptionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Petit, Moyen, Grand'**
  String get fieldOptionsHint;

  /// No description provided for @fieldRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Champ retiré. Ce qui était rempli reste gardé.'**
  String get fieldRemoved;

  /// No description provided for @fieldUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité (facultatif)'**
  String get fieldUnit;

  /// No description provided for @fieldUnitHint.
  ///
  /// In fr, this message translates to:
  /// **'cm, kg, litres…'**
  String get fieldUnitHint;

  /// No description provided for @fields.
  ///
  /// In fr, this message translates to:
  /// **'Champs'**
  String get fields;

  /// No description provided for @fieldsAndSteps.
  ///
  /// In fr, this message translates to:
  /// **'Champs et étapes'**
  String get fieldsAndSteps;

  /// No description provided for @fieldsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun champ ajouté. Ajoute ce que tu veux retenir en plus.'**
  String get fieldsEmpty;

  /// No description provided for @fieldsOnly.
  ///
  /// In fr, this message translates to:
  /// **'Champs'**
  String get fieldsOnly;

  /// No description provided for @fillThis.
  ///
  /// In fr, this message translates to:
  /// **'Il manque cette réponse.'**
  String get fillThis;

  /// No description provided for @finished.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get finished;

  /// No description provided for @firstItem.
  ///
  /// In fr, this message translates to:
  /// **'Ton premier article'**
  String get firstItem;

  /// No description provided for @firstItemHint.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif. Tu pourras le faire plus tard.'**
  String get firstItemHint;

  /// No description provided for @firstRented.
  ///
  /// In fr, this message translates to:
  /// **'Ce que tu loues'**
  String get firstRented;

  /// No description provided for @firstSub.
  ///
  /// In fr, this message translates to:
  /// **'Choisis une ou plusieurs activités.'**
  String get firstSub;

  /// No description provided for @firstTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que fais-tu dans la vie ?'**
  String get firstTitle;

  /// No description provided for @forMaking.
  ///
  /// In fr, this message translates to:
  /// **'Pour fabriquer'**
  String get forMaking;

  /// No description provided for @forStock.
  ///
  /// In fr, this message translates to:
  /// **'Pour revendre'**
  String get forStock;

  /// No description provided for @forWhom.
  ///
  /// In fr, this message translates to:
  /// **'Pour qui'**
  String get forWhom;

  /// No description provided for @forgot.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgot;

  /// No description provided for @forgotSub.
  ///
  /// In fr, this message translates to:
  /// **'Nous t’envoyons un code par e-mail.'**
  String get forgotSub;

  /// No description provided for @found.
  ///
  /// In fr, this message translates to:
  /// **'Trouvé en comptant'**
  String get found;

  /// No description provided for @fourFigures.
  ///
  /// In fr, this message translates to:
  /// **'Quatre chiffres'**
  String get fourFigures;

  /// No description provided for @freeOut.
  ///
  /// In fr, this message translates to:
  /// **'{free} disponibles, {out} sortis'**
  String freeOut(String free, String out);

  /// No description provided for @fromTo.
  ///
  /// In fr, this message translates to:
  /// **'du {from} au {to}'**
  String fromTo(String from, String to);

  /// No description provided for @ftChoice.
  ///
  /// In fr, this message translates to:
  /// **'Choix'**
  String get ftChoice;

  /// No description provided for @ftContact.
  ///
  /// In fr, this message translates to:
  /// **'Personne'**
  String get ftContact;

  /// No description provided for @ftDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get ftDate;

  /// No description provided for @ftLong.
  ///
  /// In fr, this message translates to:
  /// **'Texte long'**
  String get ftLong;

  /// No description provided for @ftMoney.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get ftMoney;

  /// No description provided for @ftNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre'**
  String get ftNumber;

  /// No description provided for @ftText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get ftText;

  /// No description provided for @ftTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get ftTime;

  /// No description provided for @ftYesNo.
  ///
  /// In fr, this message translates to:
  /// **'Oui ou non'**
  String get ftYesNo;

  /// No description provided for @gBuy.
  ///
  /// In fr, this message translates to:
  /// **'J’ai acheté'**
  String get gBuy;

  /// No description provided for @gBuyHint.
  ///
  /// In fr, this message translates to:
  /// **'Marchandise ou matière'**
  String get gBuyHint;

  /// No description provided for @gCollect.
  ///
  /// In fr, this message translates to:
  /// **'On m’a payé'**
  String get gCollect;

  /// No description provided for @gCollectHint.
  ///
  /// In fr, this message translates to:
  /// **'Une dette ou une avance'**
  String get gCollectHint;

  /// No description provided for @gCountBox.
  ///
  /// In fr, this message translates to:
  /// **'Compter ma caisse'**
  String get gCountBox;

  /// No description provided for @gCountBoxHint.
  ///
  /// In fr, this message translates to:
  /// **'Corriger si l’argent ne tombe pas juste'**
  String get gCountBoxHint;

  /// No description provided for @gCountItem.
  ///
  /// In fr, this message translates to:
  /// **'Compter mon stock'**
  String get gCountItem;

  /// No description provided for @gCountItemHint.
  ///
  /// In fr, this message translates to:
  /// **'Corriger ce qui reste vraiment'**
  String get gCountItemHint;

  /// No description provided for @gDraw.
  ///
  /// In fr, this message translates to:
  /// **'J’ai pris pour moi'**
  String get gDraw;

  /// No description provided for @gDrawHint.
  ///
  /// In fr, this message translates to:
  /// **'Maison, école, courses'**
  String get gDrawHint;

  /// No description provided for @gExpense.
  ///
  /// In fr, this message translates to:
  /// **'J’ai dépensé'**
  String get gExpense;

  /// No description provided for @gExpenseHint.
  ///
  /// In fr, this message translates to:
  /// **'Transport, loyer, électricité'**
  String get gExpenseHint;

  /// No description provided for @gMake.
  ///
  /// In fr, this message translates to:
  /// **'J’ai fabriqué'**
  String get gMake;

  /// No description provided for @gMakeHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au stock ce que tu as préparé'**
  String get gMakeHint;

  /// No description provided for @gOpenDebt.
  ///
  /// In fr, this message translates to:
  /// **'Une ancienne dette'**
  String get gOpenDebt;

  /// No description provided for @gOpenDebtHint.
  ///
  /// In fr, this message translates to:
  /// **'D’avant ce carnet'**
  String get gOpenDebtHint;

  /// No description provided for @gOrder.
  ///
  /// In fr, this message translates to:
  /// **'Une commande'**
  String get gOrder;

  /// No description provided for @gPay.
  ///
  /// In fr, this message translates to:
  /// **'J’ai remboursé'**
  String get gPay;

  /// No description provided for @gPayHint.
  ///
  /// In fr, this message translates to:
  /// **'Un fournisseur, une dette'**
  String get gPayHint;

  /// No description provided for @gPut.
  ///
  /// In fr, this message translates to:
  /// **'J’ai mis de l’argent'**
  String get gPut;

  /// No description provided for @gPutHint.
  ///
  /// In fr, this message translates to:
  /// **'De ma poche vers mes activités'**
  String get gPutHint;

  /// No description provided for @gSell.
  ///
  /// In fr, this message translates to:
  /// **'J’ai vendu'**
  String get gSell;

  /// No description provided for @gSellHint.
  ///
  /// In fr, this message translates to:
  /// **'Un article, un service, une commande'**
  String get gSellHint;

  /// No description provided for @gTransfer.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déplacé de l’argent'**
  String get gTransfer;

  /// No description provided for @gTransferHint.
  ///
  /// In fr, this message translates to:
  /// **'D’une caisse ou d’une activité à une autre'**
  String get gTransferHint;

  /// No description provided for @gesture.
  ///
  /// In fr, this message translates to:
  /// **'Geste'**
  String get gesture;

  /// No description provided for @gestureOf.
  ///
  /// In fr, this message translates to:
  /// **'Geste {i} sur {n}'**
  String gestureOf(int i, int n);

  /// No description provided for @givesQty.
  ///
  /// In fr, this message translates to:
  /// **'Donne combien de pièces ?'**
  String get givesQty;

  /// No description provided for @gone.
  ///
  /// In fr, this message translates to:
  /// **'Introuvable'**
  String get gone;

  /// No description provided for @goneBody.
  ///
  /// In fr, this message translates to:
  /// **'Cet élément a été supprimé.'**
  String get goneBody;

  /// No description provided for @haveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déjà un compte'**
  String get haveAccount;

  /// No description provided for @haveCode.
  ///
  /// In fr, this message translates to:
  /// **'J’ai reçu un code d’invitation'**
  String get haveCode;

  /// No description provided for @heOwesYou.
  ///
  /// In fr, this message translates to:
  /// **'Te doit'**
  String get heOwesYou;

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get hello;

  /// No description provided for @helloName.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String helloName(String name);

  /// No description provided for @helps.
  ///
  /// In fr, this message translates to:
  /// **'Pour aider quelle activité ?'**
  String get helps;

  /// No description provided for @hidden.
  ///
  /// In fr, this message translates to:
  /// **'Masqué'**
  String get hidden;

  /// No description provided for @hide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get hide;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @history.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get history;

  /// No description provided for @howManyNow.
  ///
  /// In fr, this message translates to:
  /// **'Combien en as-tu maintenant ?'**
  String get howManyNow;

  /// No description provided for @howManyStart.
  ///
  /// In fr, this message translates to:
  /// **'Combien en avais-tu au départ ?'**
  String get howManyStart;

  /// No description provided for @howManyStartHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour corriger ce qui reste, utilise plutôt « Compter mon stock ».'**
  String get howManyStartHint;

  /// No description provided for @howMuch.
  ///
  /// In fr, this message translates to:
  /// **'Combien ?'**
  String get howMuch;

  /// No description provided for @howYouWork.
  ///
  /// In fr, this message translates to:
  /// **'Comment travailles-tu ?'**
  String get howYouWork;

  /// No description provided for @iBelow.
  ///
  /// In fr, this message translates to:
  /// **'{name} se vend à perte'**
  String iBelow(String name);

  /// No description provided for @iBelowBody.
  ///
  /// In fr, this message translates to:
  /// **'Tu le vends {price} et il te coûte {cost}.'**
  String iBelowBody(String price, String cost);

  /// No description provided for @iBest.
  ///
  /// In fr, this message translates to:
  /// **'{name} est ce qui rapporte le plus'**
  String iBest(String name);

  /// No description provided for @iBestBody.
  ///
  /// In fr, this message translates to:
  /// **'{money} gagnés ce mois.'**
  String iBestBody(String money);

  /// No description provided for @iDraws.
  ///
  /// In fr, this message translates to:
  /// **'Tu prends plus que tu ne gagnes'**
  String get iDraws;

  /// No description provided for @iDrawsBody.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois : {drawn} pris pour toi, {gain} gagnés.'**
  String iDrawsBody(String drawn, String gain);

  /// No description provided for @iLosing.
  ///
  /// In fr, this message translates to:
  /// **'{name} perd de l’argent'**
  String iLosing(String name);

  /// No description provided for @iLosingBody.
  ///
  /// In fr, this message translates to:
  /// **'{money} perdus ce mois.'**
  String iLosingBody(String money);

  /// No description provided for @iLow.
  ///
  /// In fr, this message translates to:
  /// **'{name} : il en reste {qty}'**
  String iLow(String name, String qty);

  /// No description provided for @iOverdue.
  ///
  /// In fr, this message translates to:
  /// **'{name} te doit {money}'**
  String iOverdue(String name, String money);

  /// No description provided for @iOweThem.
  ///
  /// In fr, this message translates to:
  /// **'Je leur dois'**
  String get iOweThem;

  /// No description provided for @iNoCost.
  ///
  /// In fr, this message translates to:
  /// **'Combien te coûte {item} ?'**
  String iNoCost(String item);

  /// No description provided for @iNoCostBody.
  ///
  /// In fr, this message translates to:
  /// **'Sans ce chiffre, ton gain paraît plus grand qu’il ne l’est.'**
  String get iNoCostBody;

  /// No description provided for @outOnly.
  ///
  /// In fr, this message translates to:
  /// **'{out} sortis'**
  String outOnly(String out);

  /// No description provided for @icon.
  ///
  /// In fr, this message translates to:
  /// **'Icône'**
  String get icon;

  /// No description provided for @inAll.
  ///
  /// In fr, this message translates to:
  /// **'{money} en tout'**
  String inAll(String money);

  /// No description provided for @inProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get inProgress;

  /// No description provided for @inviteHow.
  ///
  /// In fr, this message translates to:
  /// **'La personne installe Asakim, crée son compte, puis entre ce code dans « Équipe ». Il sert une fois et expire dans 7 jours.'**
  String get inviteHow;

  /// No description provided for @inviteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Rejoins-moi sur Asakim. Ouvre {url}, crée ton compte, puis va dans Moi, Équipe et entre ce code : {code}'**
  String inviteMessage(String code, String url);

  /// No description provided for @inviteSomeone.
  ///
  /// In fr, this message translates to:
  /// **'Inviter quelqu’un'**
  String get inviteSomeone;

  /// No description provided for @isSupplier.
  ///
  /// In fr, this message translates to:
  /// **'C’est un fournisseur'**
  String get isSupplier;

  /// No description provided for @itCost.
  ///
  /// In fr, this message translates to:
  /// **'Ce que ça t’a coûté'**
  String get itCost;

  /// No description provided for @itemDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Article supprimé. Tes anciens gestes restent justes.'**
  String get itemDeleted;

  /// No description provided for @itemName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l’article'**
  String get itemName;

  /// No description provided for @itemNature.
  ///
  /// In fr, this message translates to:
  /// **'C’est quoi ?'**
  String get itemNature;

  /// No description provided for @items.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get items;

  /// No description provided for @itemsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute ce que tu vends pour noter une vente en deux touches.'**
  String get itemsEmpty;

  /// No description provided for @itsName.
  ///
  /// In fr, this message translates to:
  /// **'Son nom'**
  String get itsName;

  /// No description provided for @itsOrder.
  ///
  /// In fr, this message translates to:
  /// **'C’est une commande'**
  String get itsOrder;

  /// No description provided for @itsOrderHint.
  ///
  /// In fr, this message translates to:
  /// **'À faire et à remettre plus tard'**
  String get itsOrderHint;

  /// No description provided for @join.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get join;

  /// No description provided for @joined.
  ///
  /// In fr, this message translates to:
  /// **'C’est fait. Tu peux noter dans l’activité partagée.'**
  String get joined;

  /// No description provided for @journalEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ce que tu notes apparaît ici, jour par jour.'**
  String get journalEmpty;

  /// No description provided for @keepSafe.
  ///
  /// In fr, this message translates to:
  /// **'Ton carnet est seulement sur ce téléphone'**
  String get keepSafe;

  /// No description provided for @keepSafeBody.
  ///
  /// In fr, this message translates to:
  /// **'Avec un compte, tu le retrouves si tu perds ou changes ton téléphone.'**
  String get keepSafeBody;

  /// No description provided for @kind.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get kind;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @lastWritten.
  ///
  /// In fr, this message translates to:
  /// **'Derniers gestes'**
  String get lastWritten;

  /// No description provided for @late.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get late;

  /// No description provided for @lateSince.
  ///
  /// In fr, this message translates to:
  /// **'en retard depuis : {day}'**
  String lateSince(String day);

  /// No description provided for @leftAmount.
  ///
  /// In fr, this message translates to:
  /// **'Il reste {money} à recevoir ou à payer.'**
  String leftAmount(String money);

  /// No description provided for @leftNow.
  ///
  /// In fr, this message translates to:
  /// **'Il en reste'**
  String get leftNow;

  /// No description provided for @leftQty.
  ///
  /// In fr, this message translates to:
  /// **'reste {qty}'**
  String leftQty(String qty);

  /// No description provided for @leftShort.
  ///
  /// In fr, this message translates to:
  /// **'reste {money}'**
  String leftShort(String money);

  /// No description provided for @leftToPay.
  ///
  /// In fr, this message translates to:
  /// **'Reste à payer'**
  String get leftToPay;

  /// No description provided for @leftToReceive.
  ///
  /// In fr, this message translates to:
  /// **'Reste à recevoir : {money}'**
  String leftToReceive(String money);

  /// No description provided for @legalNotice.
  ///
  /// In fr, this message translates to:
  /// **'Mentions légales'**
  String get legalNotice;

  /// No description provided for @less.
  ///
  /// In fr, this message translates to:
  /// **'Moins'**
  String get less;

  /// No description provided for @lessDetails.
  ///
  /// In fr, this message translates to:
  /// **'Moins de détails'**
  String get lessDetails;

  /// No description provided for @lessGestures.
  ///
  /// In fr, this message translates to:
  /// **'Moins de gestes'**
  String get lessGestures;

  /// No description provided for @linked.
  ///
  /// In fr, this message translates to:
  /// **'Lié à ce travail'**
  String get linked;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @lockCode.
  ///
  /// In fr, this message translates to:
  /// **'Code de verrouillage'**
  String get lockCode;

  /// No description provided for @lockHint.
  ///
  /// In fr, this message translates to:
  /// **'Demandé à l’ouverture'**
  String get lockHint;

  /// No description provided for @logFor.
  ///
  /// In fr, this message translates to:
  /// **'Noter pour {name}'**
  String logFor(String name);

  /// No description provided for @logHint.
  ///
  /// In fr, this message translates to:
  /// **'J’ai vendu 3 bissap à Yawa'**
  String get logHint;

  /// No description provided for @logLost.
  ///
  /// In fr, this message translates to:
  /// **'Je n’ai pas compris. Essaie « J’ai vendu 3 bissap 1500 », ou touche un geste.'**
  String get logLost;

  /// No description provided for @logSay.
  ///
  /// In fr, this message translates to:
  /// **'Dis ce que tu viens de faire'**
  String get logSay;

  /// No description provided for @logTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que viens-tu de faire ?'**
  String get logTitle;

  /// No description provided for @losesMoney.
  ///
  /// In fr, this message translates to:
  /// **'Perd de l’argent'**
  String get losesMoney;

  /// No description provided for @lost.
  ///
  /// In fr, this message translates to:
  /// **'Perdu en comptant'**
  String get lost;

  /// No description provided for @madeCost.
  ///
  /// In fr, this message translates to:
  /// **'Ce que tu as payé pour ça (facultatif)'**
  String get madeCost;

  /// No description provided for @madeCostHint.
  ///
  /// In fr, this message translates to:
  /// **'Seulement si tu ne l’as pas déjà noté en achat.'**
  String get madeCostHint;

  /// No description provided for @makeCode.
  ///
  /// In fr, this message translates to:
  /// **'Créer le code'**
  String get makeCode;

  /// No description provided for @manage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get manage;

  /// No description provided for @material.
  ///
  /// In fr, this message translates to:
  /// **'Matière'**
  String get material;

  /// No description provided for @materialCost.
  ///
  /// In fr, this message translates to:
  /// **'Coût prévu de la matière'**
  String get materialCost;

  /// No description provided for @materialUnitCost.
  ///
  /// In fr, this message translates to:
  /// **'Prix d’une unité'**
  String get materialUnitCost;

  /// No description provided for @micFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le micro n’a pas marché. Écris ta phrase.'**
  String get micFailed;

  /// No description provided for @micRefused.
  ///
  /// In fr, this message translates to:
  /// **'Autorise le micro dans les réglages du téléphone pour parler.'**
  String get micRefused;

  /// No description provided for @missingWas.
  ///
  /// In fr, this message translates to:
  /// **'Il manquait {money}.'**
  String missingWas(String money);

  /// No description provided for @money.
  ///
  /// In fr, this message translates to:
  /// **'Argent'**
  String get money;

  /// No description provided for @moneyIn.
  ///
  /// In fr, this message translates to:
  /// **'Entrées'**
  String get moneyIn;

  /// No description provided for @moneyOf.
  ///
  /// In fr, this message translates to:
  /// **'Argent de quelle activité ? (facultatif)'**
  String get moneyOf;

  /// No description provided for @moneyOfHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisis si une activité aide une autre : Asakim retient qui doit à qui.'**
  String get moneyOfHint;

  /// No description provided for @moneyOut.
  ///
  /// In fr, this message translates to:
  /// **'Sorties'**
  String get moneyOut;

  /// No description provided for @moneyYouHave.
  ///
  /// In fr, this message translates to:
  /// **'Ton argent'**
  String get moneyYouHave;

  /// No description provided for @month.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get month;

  /// No description provided for @more.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get more;

  /// No description provided for @moreDetails.
  ///
  /// In fr, this message translates to:
  /// **'Plus de détails'**
  String get moreDetails;

  /// No description provided for @moreGestures.
  ///
  /// In fr, this message translates to:
  /// **'Autres gestes'**
  String get moreGestures;

  /// No description provided for @moveUp.
  ///
  /// In fr, this message translates to:
  /// **'Monter'**
  String get moveUp;

  /// No description provided for @name.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get name;

  /// No description provided for @nameAndIcon.
  ///
  /// In fr, this message translates to:
  /// **'Nom et icône'**
  String get nameAndIcon;

  /// No description provided for @nameFieldsSteps.
  ///
  /// In fr, this message translates to:
  /// **'Nom, champs et étapes'**
  String get nameFieldsSteps;

  /// No description provided for @nameMany.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs'**
  String get nameMany;

  /// No description provided for @nameMissing.
  ///
  /// In fr, this message translates to:
  /// **'Écris un nom.'**
  String get nameMissing;

  /// No description provided for @nameOne.
  ///
  /// In fr, this message translates to:
  /// **'Un seul'**
  String get nameOne;

  /// No description provided for @natureMaterial.
  ///
  /// In fr, this message translates to:
  /// **'Une matière'**
  String get natureMaterial;

  /// No description provided for @natureProduct.
  ///
  /// In fr, this message translates to:
  /// **'Un article'**
  String get natureProduct;

  /// No description provided for @natureService.
  ///
  /// In fr, this message translates to:
  /// **'Un service'**
  String get natureService;

  /// No description provided for @needAmount.
  ///
  /// In fr, this message translates to:
  /// **'Écris le montant.'**
  String get needAmount;

  /// No description provided for @needBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Choisis une activité.'**
  String get needBusiness;

  /// No description provided for @needItem.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un article.'**
  String get needItem;

  /// No description provided for @needOptions.
  ///
  /// In fr, this message translates to:
  /// **'Écris au moins deux choix, séparés par une virgule.'**
  String get needOptions;

  /// No description provided for @needOtherBox.
  ///
  /// In fr, this message translates to:
  /// **'Choisis une autre caisse, ou l’activité à aider.'**
  String get needOtherBox;

  /// No description provided for @needPassword.
  ///
  /// In fr, this message translates to:
  /// **'Écris ton mot de passe.'**
  String get needPassword;

  /// No description provided for @needTerms.
  ///
  /// In fr, this message translates to:
  /// **'Coche cette case pour créer ton compte.'**
  String get needTerms;

  /// No description provided for @needTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dis en quelques mots ce que c’est.'**
  String get needTitle;

  /// No description provided for @needWho.
  ///
  /// In fr, this message translates to:
  /// **'Écris le nom de la personne.'**
  String get needWho;

  /// No description provided for @neverUnder.
  ///
  /// In fr, this message translates to:
  /// **'Ne descends pas sous'**
  String get neverUnder;

  /// No description provided for @newBox.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle caisse'**
  String get newBox;

  /// No description provided for @newBusinessSub.
  ///
  /// In fr, this message translates to:
  /// **'Tes contacts et tes caisses servent aussi pour elle.'**
  String get newBusinessSub;

  /// No description provided for @newBusinessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelle nouvelle activité ?'**
  String get newBusinessTitle;

  /// No description provided for @newContact.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau contact'**
  String get newContact;

  /// No description provided for @newItem.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel article'**
  String get newItem;

  /// No description provided for @newMaterial.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle matière'**
  String get newMaterial;

  /// No description provided for @newMaterialHint.
  ///
  /// In fr, this message translates to:
  /// **'Sucre, karité, tissu…'**
  String get newMaterialHint;

  /// No description provided for @newPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPassword;

  /// No description provided for @newSection.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle section'**
  String get newSection;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get next;

  /// No description provided for @nextBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Ensuite : {name}'**
  String nextBusiness(String name);

  /// No description provided for @nextWork.
  ///
  /// In fr, this message translates to:
  /// **'Prochain travail'**
  String get nextWork;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get noAccount;

  /// No description provided for @noDate.
  ///
  /// In fr, this message translates to:
  /// **'Sans date'**
  String get noDate;

  /// No description provided for @nobodyOwes.
  ///
  /// In fr, this message translates to:
  /// **'Personne ne te doit d’argent.'**
  String get nobodyOwes;

  /// No description provided for @notNow.
  ///
  /// In fr, this message translates to:
  /// **'Pas maintenant'**
  String get notNow;

  /// No description provided for @notSignedIn.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte'**
  String get notSignedIn;

  /// No description provided for @note.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce que tu veux retenir'**
  String get noteHint;

  /// No description provided for @noteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @notesPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Notes et photos'**
  String get notesPhotos;

  /// No description provided for @nothingBetween.
  ///
  /// In fr, this message translates to:
  /// **'Rien à régler entre vous.'**
  String get nothingBetween;

  /// No description provided for @nothingFound.
  ///
  /// In fr, this message translates to:
  /// **'Rien trouvé.'**
  String get nothingFound;

  /// No description provided for @nothingHere.
  ///
  /// In fr, this message translates to:
  /// **'Rien ici.'**
  String get nothingHere;

  /// No description provided for @nothingReceived.
  ///
  /// In fr, this message translates to:
  /// **'Rien reçu pour l’instant'**
  String get nothingReceived;

  /// No description provided for @nothingToLink.
  ///
  /// In fr, this message translates to:
  /// **'Rien à lier pour l’instant.'**
  String get nothingToLink;

  /// No description provided for @nothingYet.
  ///
  /// In fr, this message translates to:
  /// **'Rien noté'**
  String get nothingYet;

  /// No description provided for @offerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter « {module} » à {name} ?'**
  String offerTitle(String module, String name);

  /// No description provided for @offline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessaie quand il revient.'**
  String get offline;

  /// No description provided for @oldDebt.
  ///
  /// In fr, this message translates to:
  /// **'Noter une ancienne dette'**
  String get oldDebt;

  /// No description provided for @oldDebtHint.
  ///
  /// In fr, this message translates to:
  /// **'Quelqu’un te devait, ou tu devais, avant ce carnet'**
  String get oldDebtHint;

  /// No description provided for @onCredit.
  ///
  /// In fr, this message translates to:
  /// **'À crédit'**
  String get onCredit;

  /// No description provided for @openAsakim.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir mon carnet'**
  String get openAsakim;

  /// No description provided for @openingHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu’il y avait dedans au premier jour.'**
  String get openingHint;

  /// No description provided for @openingMoney.
  ///
  /// In fr, this message translates to:
  /// **'Argent au départ'**
  String get openingMoney;

  /// No description provided for @orTouch.
  ///
  /// In fr, this message translates to:
  /// **'Ou touche ce que tu fais'**
  String get orTouch;

  /// No description provided for @orderWritten.
  ///
  /// In fr, this message translates to:
  /// **'Commande notée.'**
  String get orderWritten;

  /// No description provided for @otherItem.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get otherItem;

  /// No description provided for @outNow.
  ///
  /// In fr, this message translates to:
  /// **'Sortis en location'**
  String get outNow;

  /// No description provided for @ownedBy.
  ///
  /// In fr, this message translates to:
  /// **'Chez {name}'**
  String ownedBy(String name);

  /// No description provided for @owedToYou.
  ///
  /// In fr, this message translates to:
  /// **'On te doit'**
  String get owedToYou;

  /// No description provided for @owesShort.
  ///
  /// In fr, this message translates to:
  /// **'te doit'**
  String get owesShort;

  /// No description provided for @owesTo.
  ///
  /// In fr, this message translates to:
  /// **'{from} doit à {to}'**
  String owesTo(String from, String to);

  /// No description provided for @owesYou.
  ///
  /// In fr, this message translates to:
  /// **'Te doit {money}.'**
  String owesYou(String money);

  /// No description provided for @paid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get paid;

  /// No description provided for @paidHow.
  ///
  /// In fr, this message translates to:
  /// **'Payé ?'**
  String get paidHow;

  /// No description provided for @paidNow.
  ///
  /// In fr, this message translates to:
  /// **'Payé tout de suite'**
  String get paidNow;

  /// No description provided for @paidPart.
  ///
  /// In fr, this message translates to:
  /// **'En partie'**
  String get paidPart;

  /// No description provided for @partner.
  ///
  /// In fr, this message translates to:
  /// **'Associé'**
  String get partner;

  /// No description provided for @partnerCan.
  ///
  /// In fr, this message translates to:
  /// **'Voit tout dans ces activités : ventes, coûts, dépenses et gains.'**
  String get partnerCan;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @passwordAgain.
  ///
  /// In fr, this message translates to:
  /// **'Le même, encore une fois'**
  String get passwordAgain;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères au moins.'**
  String get passwordHint;

  /// No description provided for @passwordsDiffer.
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe sont différents.'**
  String get passwordsDiffer;

  /// No description provided for @payLater.
  ///
  /// In fr, this message translates to:
  /// **'À payer plus tard'**
  String get payLater;

  /// No description provided for @person.
  ///
  /// In fr, this message translates to:
  /// **'Personne'**
  String get person;

  /// No description provided for @personName.
  ///
  /// In fr, this message translates to:
  /// **'Son nom'**
  String get personName;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @phoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Avec l’indicatif du pays, pour WhatsApp : +228…'**
  String get phoneHint;

  /// No description provided for @photo.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @pickDay.
  ///
  /// In fr, this message translates to:
  /// **'Autre jour'**
  String get pickDay;

  /// No description provided for @pickPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une photo'**
  String get pickPhoto;

  /// No description provided for @pickTime.
  ///
  /// In fr, this message translates to:
  /// **'Choisir l’heure'**
  String get pickTime;

  /// No description provided for @pin.
  ///
  /// In fr, this message translates to:
  /// **'Garder à l’accueil'**
  String get pin;

  /// No description provided for @pinHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour le vendre en deux touches'**
  String get pinHint;

  /// No description provided for @planDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Prévoir la livraison'**
  String get planDelivery;

  /// No description provided for @price.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get price;

  /// No description provided for @priceNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Le prix qu’il te faut'**
  String get priceNeeded;

  /// No description provided for @privacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get privacy;

  /// No description provided for @promised.
  ///
  /// In fr, this message translates to:
  /// **'promis pour : {day}'**
  String promised(String day);

  /// No description provided for @receiptLost.
  ///
  /// In fr, this message translates to:
  /// **'Je n’ai pas pu lire ce reçu. Reprends la photo de plus près, ou remplis avec les boutons.'**
  String get receiptLost;

  /// No description provided for @receiptOffline.
  ///
  /// In fr, this message translates to:
  /// **'Il faut du réseau pour lire un reçu.'**
  String get receiptOffline;

  /// No description provided for @receiptPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photographier un reçu'**
  String get receiptPhoto;

  /// No description provided for @receiptPick.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une image'**
  String get receiptPick;

  /// No description provided for @receive.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir un paiement'**
  String get receive;

  /// No description provided for @receiveLeft.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir {money}'**
  String receiveLeft(String money);

  /// No description provided for @received.
  ///
  /// In fr, this message translates to:
  /// **'Déjà reçu'**
  String get received;

  /// No description provided for @receivedAmount.
  ///
  /// In fr, this message translates to:
  /// **'Noter {money} reçus'**
  String receivedAmount(String money);

  /// No description provided for @recipe.
  ///
  /// In fr, this message translates to:
  /// **'Recette'**
  String get recipe;

  /// No description provided for @recipeEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Dis ce qu’il faut pour le fabriquer : la matière sort du stock toute seule.'**
  String get recipeEmpty;

  /// No description provided for @recipeOf.
  ///
  /// In fr, this message translates to:
  /// **'Recette de {name}'**
  String recipeOf(String name);

  /// No description provided for @recipeUses.
  ///
  /// In fr, this message translates to:
  /// **'Il faut'**
  String get recipeUses;

  /// No description provided for @remind.
  ///
  /// In fr, this message translates to:
  /// **'Rappeler'**
  String get remind;

  /// No description provided for @remindMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}, petit rappel pour les {money} à régler. Merci !'**
  String remindMessage(String name, String money);

  /// No description provided for @remindWhatsApp.
  ///
  /// In fr, this message translates to:
  /// **'Rappeler sur WhatsApp'**
  String get remindWhatsApp;

  /// No description provided for @remove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get remove;

  /// No description provided for @removeAsk.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} ?'**
  String removeAsk(String name);

  /// No description provided for @removeBody.
  ///
  /// In fr, this message translates to:
  /// **'Son accès s’arrête tout de suite. Ce qui a été noté reste dans ton carnet.'**
  String get removeBody;

  /// No description provided for @removeField.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce champ'**
  String get removeField;

  /// No description provided for @removePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get removePhoto;

  /// No description provided for @reopen.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir'**
  String get reopen;

  /// No description provided for @reopened.
  ///
  /// In fr, this message translates to:
  /// **'C’est rouvert.'**
  String get reopened;

  /// No description provided for @repeatCode.
  ///
  /// In fr, this message translates to:
  /// **'Répète le code'**
  String get repeatCode;

  /// No description provided for @report.
  ///
  /// In fr, this message translates to:
  /// **'Bilan'**
  String get report;

  /// No description provided for @reportEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien noté sur cette période.'**
  String get reportEmpty;

  /// No description provided for @resetSub.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour {email}, un code vient de partir.'**
  String resetSub(String email);

  /// No description provided for @restore.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir une sauvegarde'**
  String get restore;

  /// No description provided for @restoreAsk.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir cette sauvegarde ?'**
  String get restoreAsk;

  /// No description provided for @restoreBody.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu’elle contient s’ajoute à ton carnet et remplace les mêmes éléments.'**
  String get restoreBody;

  /// No description provided for @restoreFailed.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n’est pas une sauvegarde d’Asakim.'**
  String get restoreFailed;

  /// No description provided for @restoreHint.
  ///
  /// In fr, this message translates to:
  /// **'Depuis un fichier gardé avant'**
  String get restoreHint;

  /// No description provided for @restored.
  ///
  /// In fr, this message translates to:
  /// **'{n} éléments remis dans ton carnet.'**
  String restored(int n);

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @saveAmount.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer {money}'**
  String saveAmount(String money);

  /// No description provided for @saveChanges.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde'**
  String get saving;

  /// No description provided for @savings.
  ///
  /// In fr, this message translates to:
  /// **'Épargne'**
  String get savings;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Chercher'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Un article, une personne, un montant'**
  String get searchHint;

  /// No description provided for @searchPerson.
  ///
  /// In fr, this message translates to:
  /// **'Un nom ou un numéro'**
  String get searchPerson;

  /// No description provided for @sectionBills.
  ///
  /// In fr, this message translates to:
  /// **'On te paie pour ça ?'**
  String get sectionBills;

  /// No description provided for @sectionBillsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute un prix, une avance et le reste à payer'**
  String get sectionBillsHint;

  /// No description provided for @sectionEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien encore. Ajoute le premier.'**
  String get sectionEmpty;

  /// No description provided for @sectionName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la section'**
  String get sectionName;

  /// No description provided for @sectionNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Formations, chantiers, abonnements…'**
  String get sectionNameHint;

  /// No description provided for @sections.
  ///
  /// In fr, this message translates to:
  /// **'Sections'**
  String get sections;

  /// No description provided for @sectionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Éteindre une section la cache. Rien n’est effacé.'**
  String get sectionsHint;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAll;

  /// No description provided for @seeAllCount.
  ///
  /// In fr, this message translates to:
  /// **'Voir les {n}'**
  String seeAllCount(int n);

  /// No description provided for @seeItem.
  ///
  /// In fr, this message translates to:
  /// **'Voir l’article'**
  String get seeItem;

  /// No description provided for @seeMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get seeMore;

  /// No description provided for @seePerson.
  ///
  /// In fr, this message translates to:
  /// **'Voir la personne'**
  String get seePerson;

  /// No description provided for @seePrice.
  ///
  /// In fr, this message translates to:
  /// **'Voir le prix'**
  String get seePrice;

  /// No description provided for @seeWhy.
  ///
  /// In fr, this message translates to:
  /// **'Voir pourquoi'**
  String get seeWhy;

  /// No description provided for @sellPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente'**
  String get sellPrice;

  /// No description provided for @seller.
  ///
  /// In fr, this message translates to:
  /// **'Vendeur'**
  String get seller;

  /// No description provided for @sellerCan.
  ///
  /// In fr, this message translates to:
  /// **'Note les ventes et fait avancer les commandes. Ne voit ni coûts, ni dépenses, ni gains.'**
  String get sellerCan;

  /// No description provided for @sellingUnder.
  ///
  /// In fr, this message translates to:
  /// **'Tu le vends {money} trop bas.'**
  String sellingUnder(String money);

  /// No description provided for @sendAgain.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer un code'**
  String get sendAgain;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get sendCode;

  /// No description provided for @serverFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le service ne répond pas bien. Ton carnet reste intact sur ce téléphone.'**
  String get serverFailed;

  /// No description provided for @services.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settings;

  /// No description provided for @shareCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get shareCode;

  /// No description provided for @shareExpense.
  ///
  /// In fr, this message translates to:
  /// **'Partager entre plusieurs activités'**
  String get shareExpense;

  /// No description provided for @shareExpenseHint.
  ///
  /// In fr, this message translates to:
  /// **'Un loyer ou un transport commun'**
  String get shareExpenseHint;

  /// No description provided for @sharedBetween.
  ///
  /// In fr, this message translates to:
  /// **'Entre lesquelles ?'**
  String get sharedBetween;

  /// No description provided for @sharedWithYou.
  ///
  /// In fr, this message translates to:
  /// **'Partagé avec toi'**
  String get sharedWithYou;

  /// No description provided for @sheetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}, des nouvelles de « {title} » : {stage}.'**
  String sheetMessage(String name, String title, String stage);

  /// No description provided for @shortPassword.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères au moins.'**
  String get shortPassword;

  /// No description provided for @show.
  ///
  /// In fr, this message translates to:
  /// **'Remettre'**
  String get show;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Me connecter'**
  String get signIn;

  /// No description provided for @signInSub.
  ///
  /// In fr, this message translates to:
  /// **'Retrouve ton carnet.'**
  String get signInSub;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Me déconnecter'**
  String get signOut;

  /// No description provided for @signOutAsk.
  ///
  /// In fr, this message translates to:
  /// **'Te déconnecter ?'**
  String get signOutAsk;

  /// No description provided for @signOutBody.
  ///
  /// In fr, this message translates to:
  /// **'Le carnet quitte ce téléphone. Il reste sauvegardé dans ton compte.'**
  String get signOutBody;

  /// No description provided for @signOutUnsent.
  ///
  /// In fr, this message translates to:
  /// **'Attention : tes derniers gestes ne sont pas encore sauvegardés. Ils seront perdus.'**
  String get signOutUnsent;

  /// No description provided for @sinceDays.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{depuis aujourd’hui} =1{depuis 1 jour} other{depuis {n} jours}}'**
  String sinceDays(int n);

  /// No description provided for @sinceStart.
  ///
  /// In fr, this message translates to:
  /// **'depuis le début'**
  String get sinceStart;

  /// No description provided for @skip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get skip;

  /// No description provided for @sold.
  ///
  /// In fr, this message translates to:
  /// **'Vendu'**
  String get sold;

  /// No description provided for @soldDone.
  ///
  /// In fr, this message translates to:
  /// **'{money} vendus.'**
  String soldDone(String money);

  /// No description provided for @soldFor.
  ///
  /// In fr, this message translates to:
  /// **'{money} vendus'**
  String soldFor(String money);

  /// No description provided for @soldQty.
  ///
  /// In fr, this message translates to:
  /// **'{qty} vendus'**
  String soldQty(String qty);

  /// No description provided for @someone.
  ///
  /// In fr, this message translates to:
  /// **'Quelqu’un'**
  String get someone;

  /// No description provided for @spentDone.
  ///
  /// In fr, this message translates to:
  /// **'{money} notés.'**
  String spentDone(String money);

  /// No description provided for @stageCancel.
  ///
  /// In fr, this message translates to:
  /// **'Fin sans vente'**
  String get stageCancel;

  /// No description provided for @stageEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin du travail'**
  String get stageEnd;

  /// No description provided for @stageName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l’étape'**
  String get stageName;

  /// No description provided for @stageNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Essayage, séchage…'**
  String get stageNameHint;

  /// No description provided for @stageUsed.
  ///
  /// In fr, this message translates to:
  /// **'Un travail en cours est à cette étape.'**
  String get stageUsed;

  /// No description provided for @stages.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get stages;

  /// No description provided for @startLater.
  ///
  /// In fr, this message translates to:
  /// **'Tu peux passer : ces montants se corrigent dans « Ton argent ».'**
  String get startLater;

  /// No description provided for @startSub.
  ///
  /// In fr, this message translates to:
  /// **'Pour que tes chiffres soient justes dès le premier jour.'**
  String get startSub;

  /// No description provided for @startTitle.
  ///
  /// In fr, this message translates to:
  /// **'Où en es-tu aujourd’hui ?'**
  String get startTitle;

  /// No description provided for @stillOwed.
  ///
  /// In fr, this message translates to:
  /// **'On te doit encore {money}.'**
  String stillOwed(String money);

  /// No description provided for @stopTalking.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter et lire'**
  String get stopTalking;

  /// No description provided for @supplier.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get supplier;

  /// No description provided for @supplierName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fournisseur'**
  String get supplierName;

  /// No description provided for @syncBusy.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde en cours'**
  String get syncBusy;

  /// No description provided for @syncOff.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore sauvegardé ailleurs'**
  String get syncOff;

  /// No description provided for @syncOffline.
  ///
  /// In fr, this message translates to:
  /// **'Sans réseau : tout sera sauvegardé à son retour'**
  String get syncOffline;

  /// No description provided for @syncSaved.
  ///
  /// In fr, this message translates to:
  /// **'Tout est sauvegardé'**
  String get syncSaved;

  /// No description provided for @syncWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt sauvegardé'**
  String get syncWaiting;

  /// No description provided for @tabDebts.
  ///
  /// In fr, this message translates to:
  /// **'Dettes'**
  String get tabDebts;

  /// No description provided for @tabHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get tabHome;

  /// No description provided for @tabJournal.
  ///
  /// In fr, this message translates to:
  /// **'Journal'**
  String get tabJournal;

  /// No description provided for @tabLog.
  ///
  /// In fr, this message translates to:
  /// **'Noter'**
  String get tabLog;

  /// No description provided for @tabMe.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get tabMe;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @takenForMe.
  ///
  /// In fr, this message translates to:
  /// **'Tu as pris {money} pour toi.'**
  String takenForMe(String money);

  /// No description provided for @talk.
  ///
  /// In fr, this message translates to:
  /// **'Parler'**
  String get talk;

  /// No description provided for @team.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get team;

  /// No description provided for @teamEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Personne pour l’instant. Invite quelqu’un sur une seule activité ou sur plusieurs.'**
  String get teamEmpty;

  /// No description provided for @teamHint.
  ///
  /// In fr, this message translates to:
  /// **'Qui note dans quelle activité'**
  String get teamHint;

  /// No description provided for @teamNeedsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pour travailler à plusieurs, chacun a son compte.'**
  String get teamNeedsAccount;

  /// No description provided for @terms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d’utilisation'**
  String get terms;

  /// No description provided for @theyOweMe.
  ///
  /// In fr, this message translates to:
  /// **'On me doit'**
  String get theyOweMe;

  /// No description provided for @toKnow.
  ///
  /// In fr, this message translates to:
  /// **'Bon à savoir'**
  String get toKnow;

  /// No description provided for @toWhomOwe.
  ///
  /// In fr, this message translates to:
  /// **'À qui dois-tu ?'**
  String get toWhomOwe;

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get today;

  /// No description provided for @todo.
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get todo;

  /// No description provided for @tomorrow.
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get tomorrow;

  /// No description provided for @tooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop d’essais. Attends quelques minutes.'**
  String get tooMany;

  /// No description provided for @total.
  ///
  /// In fr, this message translates to:
  /// **'Montant total'**
  String get total;

  /// No description provided for @totalPaid.
  ///
  /// In fr, this message translates to:
  /// **'Prix total'**
  String get totalPaid;

  /// No description provided for @tryAgain.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get tryAgain;

  /// No description provided for @underDetails.
  ///
  /// In fr, this message translates to:
  /// **'Sous « Plus de détails »'**
  String get underDetails;

  /// No description provided for @understand.
  ///
  /// In fr, this message translates to:
  /// **'Comprendre ma phrase'**
  String get understand;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @unit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get unit;

  /// No description provided for @unitHint.
  ///
  /// In fr, this message translates to:
  /// **'kg, bouteille, paire…'**
  String get unitHint;

  /// No description provided for @unpaidShort.
  ///
  /// In fr, this message translates to:
  /// **'dont {money} à payer'**
  String unpaidShort(String money);

  /// No description provided for @voiceEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Je n’ai rien entendu. Réessaie plus près du micro.'**
  String get voiceEmpty;

  /// No description provided for @voiceOffline.
  ///
  /// In fr, this message translates to:
  /// **'Il faut du réseau pour la voix. Écris ta phrase ou touche un geste.'**
  String get voiceOffline;

  /// No description provided for @waitSeconds.
  ///
  /// In fr, this message translates to:
  /// **'Trop d’essais. Attends {n} secondes.'**
  String waitSeconds(int n);

  /// No description provided for @waiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get waiting;

  /// No description provided for @warnCash.
  ///
  /// In fr, this message translates to:
  /// **'Il n’y a que {money} dans cette caisse. Tu peux noter quand même.'**
  String warnCash(String money);

  /// No description provided for @warnStock.
  ///
  /// In fr, this message translates to:
  /// **'Tu en vends plus qu’il n’en reste. Tu peux noter quand même.'**
  String get warnStock;

  /// No description provided for @warnUnder.
  ///
  /// In fr, this message translates to:
  /// **'Prévenir quand il en reste'**
  String get warnUnder;

  /// No description provided for @week.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get week;

  /// No description provided for @welcomeIn.
  ///
  /// In fr, this message translates to:
  /// **'C’est bon, ton carnet est sauvegardé.'**
  String get welcomeIn;

  /// No description provided for @what.
  ///
  /// In fr, this message translates to:
  /// **'Quoi'**
  String get what;

  /// No description provided for @whatBought.
  ///
  /// In fr, this message translates to:
  /// **'Qu’as-tu acheté ?'**
  String get whatBought;

  /// No description provided for @whatBoughtHint.
  ///
  /// In fr, this message translates to:
  /// **'Sucre, tissu, bouteilles…'**
  String get whatBoughtHint;

  /// No description provided for @whatBringsMost.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui rapporte le plus'**
  String get whatBringsMost;

  /// No description provided for @whatExpense.
  ///
  /// In fr, this message translates to:
  /// **'Pour quoi ?'**
  String get whatExpense;

  /// No description provided for @whatFor.
  ///
  /// In fr, this message translates to:
  /// **'Pour faire quoi ?'**
  String get whatFor;

  /// No description provided for @whatForMe.
  ///
  /// In fr, this message translates to:
  /// **'Pour quoi ?'**
  String get whatForMe;

  /// No description provided for @whatItCost.
  ///
  /// In fr, this message translates to:
  /// **'Ce que ça t’a coûté'**
  String get whatItCost;

  /// No description provided for @whatMade.
  ///
  /// In fr, this message translates to:
  /// **'Qu’as-tu fabriqué ?'**
  String get whatMade;

  /// No description provided for @whatRole.
  ///
  /// In fr, this message translates to:
  /// **'Que pourra faire cette personne ?'**
  String get whatRole;

  /// No description provided for @whatSold.
  ///
  /// In fr, this message translates to:
  /// **'Qu’as-tu vendu ?'**
  String get whatSold;

  /// No description provided for @whatsAppFailed.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp ne s’est pas ouvert.'**
  String get whatsAppFailed;

  /// No description provided for @when.
  ///
  /// In fr, this message translates to:
  /// **'Quand'**
  String get when;

  /// No description provided for @whereFrom.
  ///
  /// In fr, this message translates to:
  /// **'Avec quel argent ?'**
  String get whereFrom;

  /// No description provided for @whereGoes.
  ///
  /// In fr, this message translates to:
  /// **'Où va l’argent ?'**
  String get whereGoes;

  /// No description provided for @whereItWent.
  ///
  /// In fr, this message translates to:
  /// **'Où sont parties les dépenses'**
  String get whereItWent;

  /// No description provided for @whichBox.
  ///
  /// In fr, this message translates to:
  /// **'Quelle caisse ?'**
  String get whichBox;

  /// No description provided for @whichBusiness.
  ///
  /// In fr, this message translates to:
  /// **'Pour quelle activité ?'**
  String get whichBusiness;

  /// No description provided for @whichBusinesses.
  ///
  /// In fr, this message translates to:
  /// **'Dans quelles activités ?'**
  String get whichBusinesses;

  /// No description provided for @whichItem.
  ///
  /// In fr, this message translates to:
  /// **'Quel article ?'**
  String get whichItem;

  /// No description provided for @whoIsIt.
  ///
  /// In fr, this message translates to:
  /// **'Qui ?'**
  String get whoIsIt;

  /// No description provided for @whoOwes.
  ///
  /// In fr, this message translates to:
  /// **'Qui te doit ?'**
  String get whoOwes;

  /// No description provided for @whoOwesWhom.
  ///
  /// In fr, this message translates to:
  /// **'Dans quel sens ?'**
  String get whoOwesWhom;

  /// No description provided for @whoPaid.
  ///
  /// In fr, this message translates to:
  /// **'Qui as-tu payé ?'**
  String get whoPaid;

  /// No description provided for @whoPays.
  ///
  /// In fr, this message translates to:
  /// **'Qui t’a payé ?'**
  String get whoPays;

  /// No description provided for @worseThan.
  ///
  /// In fr, this message translates to:
  /// **'{money} de moins que la période d’avant.'**
  String worseThan(String money);

  /// No description provided for @write.
  ///
  /// In fr, this message translates to:
  /// **'Noter'**
  String get write;

  /// No description provided for @writeAmount.
  ///
  /// In fr, this message translates to:
  /// **'Noter {money}'**
  String writeAmount(String money);

  /// No description provided for @writeWhatsApp.
  ///
  /// In fr, this message translates to:
  /// **'Écrire sur WhatsApp'**
  String get writeWhatsApp;

  /// No description provided for @written.
  ///
  /// In fr, this message translates to:
  /// **'C’est noté.'**
  String get written;

  /// No description provided for @writtenBy.
  ///
  /// In fr, this message translates to:
  /// **'Noté par'**
  String get writtenBy;

  /// No description provided for @wrongCode.
  ///
  /// In fr, this message translates to:
  /// **'Ce n’est pas le bon code.'**
  String get wrongCode;

  /// No description provided for @yes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get yes;

  /// No description provided for @yesAdd.
  ///
  /// In fr, this message translates to:
  /// **'Oui, ajouter'**
  String get yesAdd;

  /// No description provided for @yesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterday;

  /// No description provided for @youEarn.
  ///
  /// In fr, this message translates to:
  /// **'Tu gagnes'**
  String get youEarn;

  /// No description provided for @youLose.
  ///
  /// In fr, this message translates to:
  /// **'Tu perds'**
  String get youLose;

  /// No description provided for @youOwe.
  ///
  /// In fr, this message translates to:
  /// **'Tu lui dois {money}.'**
  String youOwe(String money);

  /// No description provided for @youOweHim.
  ///
  /// In fr, this message translates to:
  /// **'Tu lui dois'**
  String get youOweHim;

  /// No description provided for @youOweNobody.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne dois d’argent à personne.'**
  String get youOweNobody;

  /// No description provided for @youOweOthers.
  ///
  /// In fr, this message translates to:
  /// **'Tu dois'**
  String get youOweOthers;

  /// No description provided for @yourBusinesses.
  ///
  /// In fr, this message translates to:
  /// **'Tes activités'**
  String get yourBusinesses;

  /// No description provided for @yourData.
  ///
  /// In fr, this message translates to:
  /// **'Tes données'**
  String get yourData;

  /// No description provided for @yourName.
  ///
  /// In fr, this message translates to:
  /// **'Ton prénom'**
  String get yourName;

  /// No description provided for @yourSection.
  ///
  /// In fr, this message translates to:
  /// **'Ta section'**
  String get yourSection;

  /// No description provided for @moneyInside.
  ///
  /// In fr, this message translates to:
  /// **'Argent : {box}'**
  String moneyInside(String box);
}

class _TextsDelegate extends LocalizationsDelegate<Texts> {
  const _TextsDelegate();

  @override
  Future<Texts> load(Locale locale) {
    return SynchronousFuture<Texts>(lookupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

Texts lookupTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return TextsEn();
    case 'fr':
      return TextsFr();
  }

  throw FlutterError(
    'Texts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
