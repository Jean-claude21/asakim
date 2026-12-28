// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class TextsFr extends Texts {
  TextsFr([String locale = 'fr']) : super(locale);

  @override
  String get about => 'À propos';

  @override
  String get acceptTerms => 'J’accepte les conditions d’utilisation et la politique de confidentialité.';

  @override
  String get accountDeleted => 'Ton compte est supprimé.';

  @override
  String get adapt => 'Adapter';

  @override
  String adaptThis(String name) {
    return 'Adapter $name';
  }

  @override
  String get add => 'Ajouter';

  @override
  String get addBusiness => 'Ajouter une activité';

  @override
  String get addField => 'Ajouter un champ';

  @override
  String get addMaterial => 'Ajouter cette matière';

  @override
  String get addNote => 'Ajouter une note';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get addStage => 'Ajouter une étape';

  @override
  String get adminActive => 'Actives ces 7 derniers jours';

  @override
  String get adminAi => 'Demandes à l’IA ce mois';

  @override
  String get adminBusinesses => 'Activités sauvegardées';

  @override
  String get adminMembers => 'Membres invités';

  @override
  String get adminMoves => 'Gestes sauvegardés';

  @override
  String get adminNew => 'Nouvelles ces 30 derniers jours';

  @override
  String get adminPeople => 'Personnes';

  @override
  String get adminSub => 'Des nombres seulement, jamais le contenu des carnets';

  @override
  String get administration => 'Administration';

  @override
  String get advanceNow => 'Avance reçue';

  @override
  String advisedPrice(String money) {
    return 'Prix conseillé : $money.';
  }

  @override
  String get after => 'Après';

  @override
  String get agendaEmpty => 'Rien à faire. Les commandes, livraisons et rendez-vous datés arrivent ici.';

  @override
  String get agreedPrice => 'Prix convenu';

  @override
  String get aiFailed => 'La lecture automatique n’a pas marché. Remplis avec les boutons.';

  @override
  String get all => 'Tout';

  @override
  String get allContacts => 'Contacts';

  @override
  String get almostOut => 'bientôt fini';

  @override
  String get alwaysThere => 'Toujours là';

  @override
  String get amount => 'Montant';

  @override
  String andMore(int n) {
    return 'et $n de plus';
  }

  @override
  String answerBest(String name, String money) {
    return '$name : $money gagnés';
  }

  @override
  String answerCash(String money) {
    return 'Tu as $money';
  }

  @override
  String answerDrawn(String money) {
    return 'Tu as pris $money pour toi';
  }

  @override
  String answerGain(String money) {
    return 'Tu as gagné $money';
  }

  @override
  String answerLost(String money) {
    return 'Tu as perdu $money';
  }

  @override
  String get answerNone => 'Pas encore de gain à comparer.';

  @override
  String answerOwe(String money) {
    return 'Tu dois $money';
  }

  @override
  String answerOwed(String money) {
    return 'On te doit $money';
  }

  @override
  String answerSold(String money) {
    return 'Tu as vendu pour $money';
  }

  @override
  String answerSoldQty(String money, String qty) {
    return 'Tu as vendu $qty pour $money';
  }

  @override
  String answerSpent(String money) {
    return 'Tu as dépensé $money';
  }

  @override
  String answerStock(String qty) {
    return 'Il t’en reste $qty';
  }

  @override
  String answerStockValue(String money) {
    return 'Ton stock vaut $money';
  }

  @override
  String get archive => 'Archiver';

  @override
  String archiveAsk(String name) {
    return 'Archiver $name ?';
  }

  @override
  String get archiveBody =>
      'L’activité quitte l’accueil. Rien n’est effacé, et tu peux la remettre depuis « Moi ».';

  @override
  String get archiveBusiness => 'Archiver cette activité';

  @override
  String get archived => 'Activité archivée.';

  @override
  String get archivedOne => 'Archivée';

  @override
  String get asOfToday => 'aujourd’hui';

  @override
  String get back => 'Retour';

  @override
  String get backup => 'Sauvegarder dans un fichier';

  @override
  String get backupHint => 'Tout ton carnet, à garder où tu veux';

  @override
  String get badCode => 'Ce code n’est pas bon ou il a expiré.';

  @override
  String get badEmail => 'Écris une adresse comme nom@exemple.com.';

  @override
  String get badInvite => 'Ce code n’est pas bon, ou il a déjà servi.';

  @override
  String get badLogin => 'Adresse ou mot de passe incorrect.';

  @override
  String get before => 'Avant';

  @override
  String betterThan(String money) {
    return '$money de plus que la période d’avant.';
  }

  @override
  String get betweenBusinesses => 'Entre tes activités';

  @override
  String get boughtForIt => 'Acheté pour ce travail';

  @override
  String get box => 'Caisse';

  @override
  String get boxHint => 'Tontine, tiroir du marché…';

  @override
  String get boxUsed => 'Cette caisse a servi : elle ne peut pas être supprimée.';

  @override
  String get bringBack => 'Remettre';

  @override
  String get business => 'Activité';

  @override
  String get businessEmpty =>
      'Rien ce mois-ci. Note une vente ou une dépense, et tu verras ici ce que tu gagnes.';

  @override
  String get businessName => 'Nom de l’activité';

  @override
  String businessOf(int i, int n) {
    return 'Activité $i sur $n';
  }

  @override
  String businessReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tes activités sont prêtes.',
      one: 'Ton activité est prête.',
    );
    return '$_temp0';
  }

  @override
  String get byBusiness => 'Par activité';

  @override
  String get call => 'Appeler';

  @override
  String get cancel => 'Annuler';

  @override
  String get cancelBody => 'Elle passe dans « Terminé ». Tu pourras la rouvrir.';

  @override
  String cancelKeeps(String money) {
    return '$money ont déjà été reçus et restent dans ta caisse. Note un remboursement si tu les rends.';
  }

  @override
  String get change => 'Changer';

  @override
  String get changeLater => 'Tout peut se changer plus tard, sans rien perdre.';

  @override
  String get changeOnSheet => 'Se corrige sur la fiche';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get changed => 'C’est corrigé.';

  @override
  String get checkThis => 'Vérifie avant de noter';

  @override
  String get chooseCode => 'Choisis un code';

  @override
  String get chooseOne => 'Choisis au moins une activité';

  @override
  String get codeForgot => 'Retiens-le bien : personne ne peut te le redonner.';

  @override
  String get codeForgotHelp => 'Code oublié ? Réinstalle l’application, puis connecte-toi à ton compte.';

  @override
  String get codeReceived => 'Code reçu';

  @override
  String get codesDiffer => 'Les deux codes sont différents. Recommence.';

  @override
  String collectedDone(String money) {
    return '$money reçus.';
  }

  @override
  String get contactOwes => 'Il reste une dette avec cette personne. Règle-la avant de supprimer.';

  @override
  String get contactUs => 'Nous écrire';

  @override
  String get contacts => 'Clients et fournisseurs';

  @override
  String contactsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n contacts',
      one: '1 contact',
      zero: 'Aucun contact',
    );
    return '$_temp0';
  }

  @override
  String get contactsEmpty => 'Les personnes que tu notes dans une vente ou un achat arrivent ici.';

  @override
  String continueWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Continuer avec $n activités',
      one: 'Continuer avec 1 activité',
    );
    return '$_temp0';
  }

  @override
  String get correct => 'Corriger';

  @override
  String get costHint => 'Pour savoir ce que tu gagnes vraiment. Tu peux laisser vide.';

  @override
  String get costService => 'Ce qu’il te coûte à chaque fois';

  @override
  String get costUnit => 'Ce qu’un seul te coûte';

  @override
  String countedHint(String value) {
    return 'Selon ton carnet : $value';
  }

  @override
  String get countedItems => 'Combien en as-tu compté ?';

  @override
  String get countedMoney => 'Combien as-tu compté ?';

  @override
  String get createAccount => 'Créer mon compte';

  @override
  String get createAccountSub => 'Ton carnet est sauvegardé et te suit si tu changes de téléphone.';

  @override
  String get createBusiness => 'Créer cette activité';

  @override
  String get createSection => 'Créer la section';

  @override
  String get currency => 'Monnaie';

  @override
  String get currencyWarning =>
      'Les montants ne sont pas convertis : 500 reste 500 dans la nouvelle monnaie.';

  @override
  String get customer => 'Client';

  @override
  String get day => 'Jour';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountBody =>
      'Ton compte et ton carnet seront effacés du serveur et de ce téléphone. Les membres que tu as invités perdront l’accès. On ne peut pas revenir en arrière. Fais d’abord une sauvegarde dans un fichier si tu veux garder tes chiffres.';

  @override
  String get deleteForever => 'Supprimer pour toujours';

  @override
  String get deleted => 'Supprimé.';

  @override
  String get describeHint => 'Je vends du jus et je couds des robes';

  @override
  String get describeLabel => 'Dis ce que tu fais';

  @override
  String get describeNotFound => 'Je n’ai pas reconnu ton métier. Touche le plus proche, ou « Autre ».';

  @override
  String drawnDone(String money) {
    return '$money pris pour toi.';
  }

  @override
  String get dueOn => 'À remettre le';

  @override
  String get dueWhen => 'Payé quand ?';

  @override
  String get eachCarries => 'Sa part des dépenses';

  @override
  String get eachCosts => 'Ce qu’il te coûte';

  @override
  String earnEach(String money) {
    return 'Tu gagnes $money sur chacun.';
  }

  @override
  String get earned => 'Gagné';

  @override
  String earnedIn(String month) {
    return 'Gagné en $month';
  }

  @override
  String get edit => 'Modifier';

  @override
  String get editField => 'Modifier le champ';

  @override
  String get editStage => 'Modifier l’étape';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get emailTaken => 'Un compte existe déjà avec cette adresse. Connecte-toi.';

  @override
  String get enterCode => 'Ton code';

  @override
  String get expenses => 'Dépenses';

  @override
  String get exportThis => 'Envoyer vers un tableur';

  @override
  String extraWas(String money) {
    return 'Tu as trouvé $money de plus que prévu.';
  }

  @override
  String get fieldKind => 'Quel genre de réponse ?';

  @override
  String get fieldName => 'Nom du champ';

  @override
  String get fieldNameHint => 'Tour de taille, pointure, parfum…';

  @override
  String get fieldOptions => 'Les choix possibles';

  @override
  String get fieldOptionsHint => 'Petit, Moyen, Grand';

  @override
  String get fieldRemoved => 'Champ retiré. Ce qui était rempli reste gardé.';

  @override
  String get fieldUnit => 'Unité (facultatif)';

  @override
  String get fieldUnitHint => 'cm, kg, litres…';

  @override
  String get fields => 'Champs';

  @override
  String get fieldsAndSteps => 'Champs et étapes';

  @override
  String get fieldsEmpty => 'Aucun champ ajouté. Ajoute ce que tu veux retenir en plus.';

  @override
  String get fieldsOnly => 'Champs';

  @override
  String get fillThis => 'Il manque cette réponse.';

  @override
  String get finished => 'Terminé';

  @override
  String get firstItem => 'Ton premier article';

  @override
  String get firstItemHint => 'Facultatif. Tu pourras le faire plus tard.';

  @override
  String get firstRented => 'Ce que tu loues';

  @override
  String get firstSub => 'Choisis une ou plusieurs activités.';

  @override
  String get firstTitle => 'Que fais-tu dans la vie ?';

  @override
  String get forMaking => 'Pour fabriquer';

  @override
  String get forStock => 'Pour revendre';

  @override
  String get forWhom => 'Pour qui';

  @override
  String get forgot => 'Mot de passe oublié';

  @override
  String get forgotSub => 'Nous t’envoyons un code par e-mail.';

  @override
  String get found => 'Trouvé en comptant';

  @override
  String get fourFigures => 'Quatre chiffres';

  @override
  String freeOut(String free, String out) {
    return '$free disponibles, $out sortis';
  }

  @override
  String fromTo(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String get ftChoice => 'Choix';

  @override
  String get ftContact => 'Personne';

  @override
  String get ftDate => 'Date';

  @override
  String get ftLong => 'Texte long';

  @override
  String get ftMoney => 'Montant';

  @override
  String get ftNumber => 'Nombre';

  @override
  String get ftText => 'Texte';

  @override
  String get ftTime => 'Heure';

  @override
  String get ftYesNo => 'Oui ou non';

  @override
  String get gBuy => 'J’ai acheté';

  @override
  String get gBuyHint => 'Marchandise ou matière';

  @override
  String get gCollect => 'On m’a payé';

  @override
  String get gCollectHint => 'Une dette ou une avance';

  @override
  String get gCountBox => 'Compter ma caisse';

  @override
  String get gCountBoxHint => 'Corriger si l’argent ne tombe pas juste';

  @override
  String get gCountItem => 'Compter mon stock';

  @override
  String get gCountItemHint => 'Corriger ce qui reste vraiment';

  @override
  String get gDraw => 'J’ai pris pour moi';

  @override
  String get gDrawHint => 'Maison, école, courses';

  @override
  String get gExpense => 'J’ai dépensé';

  @override
  String get gExpenseHint => 'Transport, loyer, électricité';

  @override
  String get gMake => 'J’ai fabriqué';

  @override
  String get gMakeHint => 'Ajouter au stock ce que tu as préparé';

  @override
  String get gOpenDebt => 'Une ancienne dette';

  @override
  String get gOpenDebtHint => 'D’avant ce carnet';

  @override
  String get gOrder => 'Une commande';

  @override
  String get gPay => 'J’ai remboursé';

  @override
  String get gPayHint => 'Un fournisseur, une dette';

  @override
  String get gPut => 'J’ai mis de l’argent';

  @override
  String get gPutHint => 'De ma poche vers mes activités';

  @override
  String get gSell => 'J’ai vendu';

  @override
  String get gSellHint => 'Un article, un service, une commande';

  @override
  String get gTransfer => 'J’ai déplacé de l’argent';

  @override
  String get gTransferHint => 'D’une caisse ou d’une activité à une autre';

  @override
  String get gesture => 'Geste';

  @override
  String gestureOf(int i, int n) {
    return 'Geste $i sur $n';
  }

  @override
  String get givesQty => 'Donne combien de pièces ?';

  @override
  String get gone => 'Introuvable';

  @override
  String get goneBody => 'Cet élément a été supprimé.';

  @override
  String get haveAccount => 'J’ai déjà un compte';

  @override
  String get haveCode => 'J’ai reçu un code d’invitation';

  @override
  String get heOwesYou => 'Te doit';

  @override
  String get hello => 'Bonjour';

  @override
  String helloName(String name) {
    return 'Bonjour $name';
  }

  @override
  String get helps => 'Pour aider quelle activité ?';

  @override
  String get hidden => 'Masqué';

  @override
  String get hide => 'Masquer';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get history => 'Historique';

  @override
  String get howManyNow => 'Combien en as-tu maintenant ?';

  @override
  String get howManyStart => 'Combien en avais-tu au départ ?';

  @override
  String get howManyStartHint => 'Pour corriger ce qui reste, utilise plutôt « Compter mon stock ».';

  @override
  String get howMuch => 'Combien ?';

  @override
  String get howYouWork => 'Comment travailles-tu ?';

  @override
  String iBelow(String name) {
    return '$name se vend à perte';
  }

  @override
  String iBelowBody(String price, String cost) {
    return 'Tu le vends $price et il te coûte $cost.';
  }

  @override
  String iBest(String name) {
    return '$name est ce qui rapporte le plus';
  }

  @override
  String iBestBody(String money) {
    return '$money gagnés ce mois.';
  }

  @override
  String get iDraws => 'Tu prends plus que tu ne gagnes';

  @override
  String iDrawsBody(String drawn, String gain) {
    return 'Ce mois : $drawn pris pour toi, $gain gagnés.';
  }

  @override
  String iLosing(String name) {
    return '$name perd de l’argent';
  }

  @override
  String iLosingBody(String money) {
    return '$money perdus ce mois.';
  }

  @override
  String iLow(String name, String qty) {
    return '$name : il en reste $qty';
  }

  @override
  String iOverdue(String name, String money) {
    return '$name te doit $money';
  }

  @override
  String get iOweThem => 'Je leur dois';

  @override
  String iNoCost(String item) {
    return 'Combien te coûte $item ?';
  }

  @override
  String get iNoCostBody => 'Sans ce chiffre, ton gain paraît plus grand qu’il ne l’est.';

  @override
  String outOnly(String out) {
    return '$out sortis';
  }

  @override
  String get icon => 'Icône';

  @override
  String inAll(String money) {
    return '$money en tout';
  }

  @override
  String get inProgress => 'En cours';

  @override
  String get inviteHow =>
      'La personne installe Asakim, crée son compte, puis entre ce code dans « Équipe ». Il sert une fois et expire dans 7 jours.';

  @override
  String inviteMessage(String code, String url) {
    return 'Rejoins-moi sur Asakim. Ouvre $url, crée ton compte, puis va dans Moi, Équipe et entre ce code : $code';
  }

  @override
  String get inviteSomeone => 'Inviter quelqu’un';

  @override
  String get isSupplier => 'C’est un fournisseur';

  @override
  String get itCost => 'Ce que ça t’a coûté';

  @override
  String get itemDeleted => 'Article supprimé. Tes anciens gestes restent justes.';

  @override
  String get itemName => 'Nom de l’article';

  @override
  String get itemNature => 'C’est quoi ?';

  @override
  String get items => 'Articles';

  @override
  String get itemsEmpty => 'Ajoute ce que tu vends pour noter une vente en deux touches.';

  @override
  String get itsName => 'Son nom';

  @override
  String get itsOrder => 'C’est une commande';

  @override
  String get itsOrderHint => 'À faire et à remettre plus tard';

  @override
  String get join => 'Rejoindre';

  @override
  String get joined => 'C’est fait. Tu peux noter dans l’activité partagée.';

  @override
  String get journalEmpty => 'Ce que tu notes apparaît ici, jour par jour.';

  @override
  String get keepSafe => 'Ton carnet est seulement sur ce téléphone';

  @override
  String get keepSafeBody => 'Avec un compte, tu le retrouves si tu perds ou changes ton téléphone.';

  @override
  String get kind => 'Type';

  @override
  String get language => 'Langue';

  @override
  String get lastWritten => 'Derniers gestes';

  @override
  String get late => 'En retard';

  @override
  String lateSince(String day) {
    return 'en retard depuis : $day';
  }

  @override
  String leftAmount(String money) {
    return 'Il reste $money à recevoir ou à payer.';
  }

  @override
  String get leftNow => 'Il en reste';

  @override
  String leftQty(String qty) {
    return 'reste $qty';
  }

  @override
  String leftShort(String money) {
    return 'reste $money';
  }

  @override
  String get leftToPay => 'Reste à payer';

  @override
  String leftToReceive(String money) {
    return 'Reste à recevoir : $money';
  }

  @override
  String get legalNotice => 'Mentions légales';

  @override
  String get less => 'Moins';

  @override
  String get lessDetails => 'Moins de détails';

  @override
  String get lessGestures => 'Moins de gestes';

  @override
  String get linked => 'Lié à ce travail';

  @override
  String get loading => 'Chargement…';

  @override
  String get lockCode => 'Code de verrouillage';

  @override
  String get lockHint => 'Demandé à l’ouverture';

  @override
  String logFor(String name) {
    return 'Noter pour $name';
  }

  @override
  String get logHint => 'J’ai vendu 3 bissap à Yawa';

  @override
  String get logLost => 'Je n’ai pas compris. Essaie « J’ai vendu 3 bissap 1500 », ou touche un geste.';

  @override
  String get logSay => 'Dis ce que tu viens de faire';

  @override
  String get logTitle => 'Que viens-tu de faire ?';

  @override
  String get losesMoney => 'Perd de l’argent';

  @override
  String get lost => 'Perdu en comptant';

  @override
  String get madeCost => 'Ce que tu as payé pour ça (facultatif)';

  @override
  String get madeCostHint => 'Seulement si tu ne l’as pas déjà noté en achat.';

  @override
  String get makeCode => 'Créer le code';

  @override
  String get manage => 'Gérer';

  @override
  String get material => 'Matière';

  @override
  String get materialCost => 'Coût prévu de la matière';

  @override
  String get materialUnitCost => 'Prix d’une unité';

  @override
  String get micFailed => 'Le micro n’a pas marché. Écris ta phrase.';

  @override
  String get micRefused => 'Autorise le micro dans les réglages du téléphone pour parler.';

  @override
  String missingWas(String money) {
    return 'Il manquait $money.';
  }

  @override
  String get money => 'Argent';

  @override
  String get moneyIn => 'Entrées';

  @override
  String get moneyOf => 'Argent de quelle activité ? (facultatif)';

  @override
  String get moneyOfHint => 'Choisis si une activité aide une autre : Asakim retient qui doit à qui.';

  @override
  String get moneyOut => 'Sorties';

  @override
  String get moneyYouHave => 'Ton argent';

  @override
  String get month => 'Mois';

  @override
  String get more => 'Plus';

  @override
  String get moreDetails => 'Plus de détails';

  @override
  String get moreGestures => 'Autres gestes';

  @override
  String get moveUp => 'Monter';

  @override
  String get name => 'Nom';

  @override
  String get nameAndIcon => 'Nom et icône';

  @override
  String get nameFieldsSteps => 'Nom, champs et étapes';

  @override
  String get nameMany => 'Plusieurs';

  @override
  String get nameMissing => 'Écris un nom.';

  @override
  String get nameOne => 'Un seul';

  @override
  String get natureMaterial => 'Une matière';

  @override
  String get natureProduct => 'Un article';

  @override
  String get natureService => 'Un service';

  @override
  String get needAmount => 'Écris le montant.';

  @override
  String get needBusiness => 'Choisis une activité.';

  @override
  String get needItem => 'Choisis un article.';

  @override
  String get needOptions => 'Écris au moins deux choix, séparés par une virgule.';

  @override
  String get needOtherBox => 'Choisis une autre caisse, ou l’activité à aider.';

  @override
  String get needPassword => 'Écris ton mot de passe.';

  @override
  String get needTerms => 'Coche cette case pour créer ton compte.';

  @override
  String get needTitle => 'Dis en quelques mots ce que c’est.';

  @override
  String get needWho => 'Écris le nom de la personne.';

  @override
  String get neverUnder => 'Ne descends pas sous';

  @override
  String get newBox => 'Nouvelle caisse';

  @override
  String get newBusinessSub => 'Tes contacts et tes caisses servent aussi pour elle.';

  @override
  String get newBusinessTitle => 'Quelle nouvelle activité ?';

  @override
  String get newContact => 'Nouveau contact';

  @override
  String get newItem => 'Nouvel article';

  @override
  String get newMaterial => 'Nouvelle matière';

  @override
  String get newMaterialHint => 'Sucre, karité, tissu…';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get newSection => 'Nouvelle section';

  @override
  String get next => 'Continuer';

  @override
  String nextBusiness(String name) {
    return 'Ensuite : $name';
  }

  @override
  String get nextWork => 'Prochain travail';

  @override
  String get noAccount => 'Créer un compte';

  @override
  String get noDate => 'Sans date';

  @override
  String get nobodyOwes => 'Personne ne te doit d’argent.';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get notSignedIn => 'Pas de compte';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'Ce que tu veux retenir';

  @override
  String get noteLabel => 'Note';

  @override
  String get notesPhotos => 'Notes et photos';

  @override
  String get nothingBetween => 'Rien à régler entre vous.';

  @override
  String get nothingFound => 'Rien trouvé.';

  @override
  String get nothingHere => 'Rien ici.';

  @override
  String get nothingReceived => 'Rien reçu pour l’instant';

  @override
  String get nothingToLink => 'Rien à lier pour l’instant.';

  @override
  String get nothingYet => 'Rien noté';

  @override
  String offerTitle(String module, String name) {
    return 'Ajouter « $module » à $name ?';
  }

  @override
  String get offline => 'Pas de réseau. Réessaie quand il revient.';

  @override
  String get oldDebt => 'Noter une ancienne dette';

  @override
  String get oldDebtHint => 'Quelqu’un te devait, ou tu devais, avant ce carnet';

  @override
  String get onCredit => 'À crédit';

  @override
  String get openAsakim => 'Ouvrir mon carnet';

  @override
  String get openingHint => 'Ce qu’il y avait dedans au premier jour.';

  @override
  String get openingMoney => 'Argent au départ';

  @override
  String get orTouch => 'Ou touche ce que tu fais';

  @override
  String get orderWritten => 'Commande notée.';

  @override
  String get otherItem => 'Autre';

  @override
  String get outNow => 'Sortis en location';

  @override
  String ownedBy(String name) {
    return 'Chez $name';
  }

  @override
  String get owedToYou => 'On te doit';

  @override
  String get owesShort => 'te doit';

  @override
  String owesTo(String from, String to) {
    return '$from doit à $to';
  }

  @override
  String owesYou(String money) {
    return 'Te doit $money.';
  }

  @override
  String get paid => 'Payé';

  @override
  String get paidHow => 'Payé ?';

  @override
  String get paidNow => 'Payé tout de suite';

  @override
  String get paidPart => 'En partie';

  @override
  String get partner => 'Associé';

  @override
  String get partnerCan => 'Voit tout dans ces activités : ventes, coûts, dépenses et gains.';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordAgain => 'Le même, encore une fois';

  @override
  String get passwordHint => '8 caractères au moins.';

  @override
  String get passwordsDiffer => 'Les deux mots de passe sont différents.';

  @override
  String get payLater => 'À payer plus tard';

  @override
  String get person => 'Personne';

  @override
  String get personName => 'Son nom';

  @override
  String get phone => 'Téléphone';

  @override
  String get phoneHint => 'Avec l’indicatif du pays, pour WhatsApp : +228…';

  @override
  String get photo => 'Photo';

  @override
  String get pickDay => 'Autre jour';

  @override
  String get pickPhoto => 'Choisir une photo';

  @override
  String get pickTime => 'Choisir l’heure';

  @override
  String get pin => 'Garder à l’accueil';

  @override
  String get pinHint => 'Pour le vendre en deux touches';

  @override
  String get planDelivery => 'Prévoir la livraison';

  @override
  String get price => 'Prix';

  @override
  String get priceNeeded => 'Le prix qu’il te faut';

  @override
  String get privacy => 'Confidentialité';

  @override
  String promised(String day) {
    return 'promis pour : $day';
  }

  @override
  String get receiptLost =>
      'Je n’ai pas pu lire ce reçu. Reprends la photo de plus près, ou remplis avec les boutons.';

  @override
  String get receiptOffline => 'Il faut du réseau pour lire un reçu.';

  @override
  String get receiptPhoto => 'Photographier un reçu';

  @override
  String get receiptPick => 'Choisir une image';

  @override
  String get receive => 'Recevoir un paiement';

  @override
  String receiveLeft(String money) {
    return 'Recevoir $money';
  }

  @override
  String get received => 'Déjà reçu';

  @override
  String receivedAmount(String money) {
    return 'Noter $money reçus';
  }

  @override
  String get recipe => 'Recette';

  @override
  String get recipeEmpty => 'Dis ce qu’il faut pour le fabriquer : la matière sort du stock toute seule.';

  @override
  String recipeOf(String name) {
    return 'Recette de $name';
  }

  @override
  String get recipeUses => 'Il faut';

  @override
  String get remind => 'Rappeler';

  @override
  String remindMessage(String name, String money) {
    return 'Bonjour $name, petit rappel pour les $money à régler. Merci !';
  }

  @override
  String get remindWhatsApp => 'Rappeler sur WhatsApp';

  @override
  String get remove => 'Retirer';

  @override
  String removeAsk(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get removeBody => 'Son accès s’arrête tout de suite. Ce qui a été noté reste dans ton carnet.';

  @override
  String get removeField => 'Retirer ce champ';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get reopen => 'Rouvrir';

  @override
  String get reopened => 'C’est rouvert.';

  @override
  String get repeatCode => 'Répète le code';

  @override
  String get report => 'Bilan';

  @override
  String get reportEmpty => 'Rien noté sur cette période.';

  @override
  String resetSub(String email) {
    return 'Si un compte existe pour $email, un code vient de partir.';
  }

  @override
  String get restore => 'Rouvrir une sauvegarde';

  @override
  String get restoreAsk => 'Rouvrir cette sauvegarde ?';

  @override
  String get restoreBody => 'Ce qu’elle contient s’ajoute à ton carnet et remplace les mêmes éléments.';

  @override
  String get restoreFailed => 'Ce fichier n’est pas une sauvegarde d’Asakim.';

  @override
  String get restoreHint => 'Depuis un fichier gardé avant';

  @override
  String restored(int n) {
    return '$n éléments remis dans ton carnet.';
  }

  @override
  String get save => 'Enregistrer';

  @override
  String saveAmount(String money) {
    return 'Enregistrer $money';
  }

  @override
  String get saveChanges => 'Enregistrer';

  @override
  String get saving => 'Sauvegarde';

  @override
  String get savings => 'Épargne';

  @override
  String get search => 'Chercher';

  @override
  String get searchHint => 'Un article, une personne, un montant';

  @override
  String get searchPerson => 'Un nom ou un numéro';

  @override
  String get sectionBills => 'On te paie pour ça ?';

  @override
  String get sectionBillsHint => 'Ajoute un prix, une avance et le reste à payer';

  @override
  String get sectionEmpty => 'Rien encore. Ajoute le premier.';

  @override
  String get sectionName => 'Nom de la section';

  @override
  String get sectionNameHint => 'Formations, chantiers, abonnements…';

  @override
  String get sections => 'Sections';

  @override
  String get sectionsHint => 'Éteindre une section la cache. Rien n’est effacé.';

  @override
  String get seeAll => 'Tout voir';

  @override
  String seeAllCount(int n) {
    return 'Voir les $n';
  }

  @override
  String get seeItem => 'Voir l’article';

  @override
  String get seeMore => 'Voir plus';

  @override
  String get seePerson => 'Voir la personne';

  @override
  String get seePrice => 'Voir le prix';

  @override
  String get seeWhy => 'Voir pourquoi';

  @override
  String get sellPrice => 'Prix de vente';

  @override
  String get seller => 'Vendeur';

  @override
  String get sellerCan =>
      'Note les ventes et fait avancer les commandes. Ne voit ni coûts, ni dépenses, ni gains.';

  @override
  String sellingUnder(String money) {
    return 'Tu le vends $money trop bas.';
  }

  @override
  String get sendAgain => 'Renvoyer un code';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get serverFailed => 'Le service ne répond pas bien. Ton carnet reste intact sur ce téléphone.';

  @override
  String get services => 'Services';

  @override
  String get settings => 'Réglages';

  @override
  String get shareCode => 'Envoyer le code';

  @override
  String get shareExpense => 'Partager entre plusieurs activités';

  @override
  String get shareExpenseHint => 'Un loyer ou un transport commun';

  @override
  String get sharedBetween => 'Entre lesquelles ?';

  @override
  String get sharedWithYou => 'Partagé avec toi';

  @override
  String sheetMessage(String name, String title, String stage) {
    return 'Bonjour $name, des nouvelles de « $title » : $stage.';
  }

  @override
  String get shortPassword => '8 caractères au moins.';

  @override
  String get show => 'Remettre';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get signIn => 'Me connecter';

  @override
  String get signInSub => 'Retrouve ton carnet.';

  @override
  String get signOut => 'Me déconnecter';

  @override
  String get signOutAsk => 'Te déconnecter ?';

  @override
  String get signOutBody => 'Le carnet quitte ce téléphone. Il reste sauvegardé dans ton compte.';

  @override
  String get signOutUnsent =>
      'Attention : tes derniers gestes ne sont pas encore sauvegardés. Ils seront perdus.';

  @override
  String sinceDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'depuis $n jours',
      one: 'depuis 1 jour',
      zero: 'depuis aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get sinceStart => 'depuis le début';

  @override
  String get skip => 'Passer';

  @override
  String get sold => 'Vendu';

  @override
  String soldDone(String money) {
    return '$money vendus.';
  }

  @override
  String soldFor(String money) {
    return '$money vendus';
  }

  @override
  String soldQty(String qty) {
    return '$qty vendus';
  }

  @override
  String get someone => 'Quelqu’un';

  @override
  String spentDone(String money) {
    return '$money notés.';
  }

  @override
  String get stageCancel => 'Fin sans vente';

  @override
  String get stageEnd => 'Fin du travail';

  @override
  String get stageName => 'Nom de l’étape';

  @override
  String get stageNameHint => 'Essayage, séchage…';

  @override
  String get stageUsed => 'Un travail en cours est à cette étape.';

  @override
  String get stages => 'Étapes';

  @override
  String get startLater => 'Tu peux passer : ces montants se corrigent dans « Ton argent ».';

  @override
  String get startSub => 'Pour que tes chiffres soient justes dès le premier jour.';

  @override
  String get startTitle => 'Où en es-tu aujourd’hui ?';

  @override
  String stillOwed(String money) {
    return 'On te doit encore $money.';
  }

  @override
  String get stopTalking => 'Arrêter et lire';

  @override
  String get supplier => 'Fournisseur';

  @override
  String get supplierName => 'Nom du fournisseur';

  @override
  String get syncBusy => 'Sauvegarde en cours';

  @override
  String get syncOff => 'Pas encore sauvegardé ailleurs';

  @override
  String get syncOffline => 'Sans réseau : tout sera sauvegardé à son retour';

  @override
  String get syncSaved => 'Tout est sauvegardé';

  @override
  String get syncWaiting => 'Bientôt sauvegardé';

  @override
  String get tabDebts => 'Dettes';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabJournal => 'Journal';

  @override
  String get tabLog => 'Noter';

  @override
  String get tabMe => 'Moi';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String takenForMe(String money) {
    return 'Tu as pris $money pour toi.';
  }

  @override
  String get talk => 'Parler';

  @override
  String get team => 'Équipe';

  @override
  String get teamEmpty =>
      'Personne pour l’instant. Invite quelqu’un sur une seule activité ou sur plusieurs.';

  @override
  String get teamHint => 'Qui note dans quelle activité';

  @override
  String get teamNeedsAccount => 'Pour travailler à plusieurs, chacun a son compte.';

  @override
  String get terms => 'Conditions d’utilisation';

  @override
  String get theyOweMe => 'On me doit';

  @override
  String get toKnow => 'Bon à savoir';

  @override
  String get toWhomOwe => 'À qui dois-tu ?';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get todo => 'À faire';

  @override
  String get tomorrow => 'Demain';

  @override
  String get tooMany => 'Trop d’essais. Attends quelques minutes.';

  @override
  String get total => 'Montant total';

  @override
  String get totalPaid => 'Prix total';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get underDetails => 'Sous « Plus de détails »';

  @override
  String get understand => 'Comprendre ma phrase';

  @override
  String get undo => 'Annuler';

  @override
  String get unit => 'Unité';

  @override
  String get unitHint => 'kg, bouteille, paire…';

  @override
  String unpaidShort(String money) {
    return 'dont $money à payer';
  }

  @override
  String get voiceEmpty => 'Je n’ai rien entendu. Réessaie plus près du micro.';

  @override
  String get voiceOffline => 'Il faut du réseau pour la voix. Écris ta phrase ou touche un geste.';

  @override
  String waitSeconds(int n) {
    return 'Trop d’essais. Attends $n secondes.';
  }

  @override
  String get waiting => 'En attente';

  @override
  String warnCash(String money) {
    return 'Il n’y a que $money dans cette caisse. Tu peux noter quand même.';
  }

  @override
  String get warnStock => 'Tu en vends plus qu’il n’en reste. Tu peux noter quand même.';

  @override
  String get warnUnder => 'Prévenir quand il en reste';

  @override
  String get week => 'Semaine';

  @override
  String get welcomeIn => 'C’est bon, ton carnet est sauvegardé.';

  @override
  String get what => 'Quoi';

  @override
  String get whatBought => 'Qu’as-tu acheté ?';

  @override
  String get whatBoughtHint => 'Sucre, tissu, bouteilles…';

  @override
  String get whatBringsMost => 'Ce qui rapporte le plus';

  @override
  String get whatExpense => 'Pour quoi ?';

  @override
  String get whatFor => 'Pour faire quoi ?';

  @override
  String get whatForMe => 'Pour quoi ?';

  @override
  String get whatItCost => 'Ce que ça t’a coûté';

  @override
  String get whatMade => 'Qu’as-tu fabriqué ?';

  @override
  String get whatRole => 'Que pourra faire cette personne ?';

  @override
  String get whatSold => 'Qu’as-tu vendu ?';

  @override
  String get whatsAppFailed => 'WhatsApp ne s’est pas ouvert.';

  @override
  String get when => 'Quand';

  @override
  String get whereFrom => 'Avec quel argent ?';

  @override
  String get whereGoes => 'Où va l’argent ?';

  @override
  String get whereItWent => 'Où sont parties les dépenses';

  @override
  String get whichBox => 'Quelle caisse ?';

  @override
  String get whichBusiness => 'Pour quelle activité ?';

  @override
  String get whichBusinesses => 'Dans quelles activités ?';

  @override
  String get whichItem => 'Quel article ?';

  @override
  String get whoIsIt => 'Qui ?';

  @override
  String get whoOwes => 'Qui te doit ?';

  @override
  String get whoOwesWhom => 'Dans quel sens ?';

  @override
  String get whoPaid => 'Qui as-tu payé ?';

  @override
  String get whoPays => 'Qui t’a payé ?';

  @override
  String worseThan(String money) {
    return '$money de moins que la période d’avant.';
  }

  @override
  String get write => 'Noter';

  @override
  String writeAmount(String money) {
    return 'Noter $money';
  }

  @override
  String get writeWhatsApp => 'Écrire sur WhatsApp';

  @override
  String get written => 'C’est noté.';

  @override
  String get writtenBy => 'Noté par';

  @override
  String get wrongCode => 'Ce n’est pas le bon code.';

  @override
  String get yes => 'Oui';

  @override
  String get yesAdd => 'Oui, ajouter';

  @override
  String get yesterday => 'Hier';

  @override
  String get youEarn => 'Tu gagnes';

  @override
  String get youLose => 'Tu perds';

  @override
  String youOwe(String money) {
    return 'Tu lui dois $money.';
  }

  @override
  String get youOweHim => 'Tu lui dois';

  @override
  String get youOweNobody => 'Tu ne dois d’argent à personne.';

  @override
  String get youOweOthers => 'Tu dois';

  @override
  String get yourBusinesses => 'Tes activités';

  @override
  String get yourData => 'Tes données';

  @override
  String get yourName => 'Ton prénom';

  @override
  String get yourSection => 'Ta section';

  @override
  String moneyInside(String box) {
    return 'Argent : $box';
  }
}
