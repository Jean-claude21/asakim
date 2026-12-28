export type Part = [string, ...string[]];
interface Texts {
  notice: { title: string; parts: Part[] };
  terms: { title: string; parts: Part[] };
  privacy: { title: string; parts: Part[] };
}

export const fr: Texts = {
  notice: {
    title: 'Mentions légales',
    parts: [
      ['Éditeur', 'Asakim est une application éditée par Kete (kete.digital), activité indépendante.', 'Contact : contact@kete.digital'],
      [
        'Hébergeurs et prestataires',
        '- Base de données : Neon, Inc., dans un centre de données à Francfort, Allemagne (Union européenne).',
        '- Serveur de l’application : Contabo GmbH, Aschauer Straße 32a, 81549 Munich, Allemagne.',
        '- Envoi des e-mails : Resend, Inc.',
        '- Lecture des phrases, de la voix et des reçus : OpenAI.',
      ],
      ['Propriété', 'Le nom Asakim, ses textes et son interface appartiennent à Kete. Ce que tu notes dans ton carnet t’appartient.'],
      ['Signaler un problème', 'Écris à contact@kete.digital en décrivant ce que tu as vu.'],
    ],
  },
  terms: {
    title: 'Conditions d’utilisation',
    parts: [
      [
        'Le service',
        'Asakim est un carnet pour suivre une ou plusieurs activités : ventes, dépenses, dettes, commandes, stock. Il est en construction et change encore. Aucun paiement n’est demandé aujourd’hui.',
        'Asakim ne tient pas une comptabilité officielle et ne déplace pas d’argent : il retient ce que tu notes et fait les calculs.',
      ],
      ['Avec ou sans compte', 'Tu peux l’utiliser sans compte : ton carnet reste alors seulement sur ton téléphone. Avec un compte, il est aussi sauvegardé sur nos serveurs.'],
      ['Ton compte', 'Il est personnel. Garde ton mot de passe pour toi. Si quelqu’un le connaît, change-le avec « Mot de passe oublié ».'],
      ['Les personnes que tu notes', 'Quand tu écris le nom ou le numéro d’un client, note seulement ce qui sert à ton activité, et respecte les règles de ton pays.'],
      ['Les personnes que tu invites', 'Tu choisis les activités qu’elles voient et leur rôle. Tu peux leur retirer l’accès à tout moment.'],
      ['L’aide automatique', 'Elle peut se tromper. Rien n’est enregistré sans ta validation : vérifie le montant avant de noter.'],
      ['Ce qui est interdit', 'Utiliser Asakim pour une activité illégale, pour nuire à quelqu’un ou pour attaquer le service.'],
      ['Disponibilité et responsabilité', 'Kete fait de son mieux pour que le service marche sans interruption, sans pouvoir le garantir. Pense à faire une sauvegarde dans un fichier. Kete répond des dommages directs causés par un manquement prouvé à ses obligations, pas des dommages indirects.'],
      ['Fin', 'Tu peux supprimer ton compte toi-même dans « Moi ». Kete peut fermer un compte utilisé contre ces règles, après t’avoir prévenu quand c’est possible.'],
      ['Droit applicable', 'Le droit du pays où Kete exerce s’applique, sous réserve des règles obligatoires de ton pays. En cas de désaccord, nous cherchons d’abord une solution amiable pendant 30 jours.'],
    ],
  },
  privacy: {
    title: 'Confidentialité et cookies',
    parts: [
      ['Responsable', 'Kete, contact@kete.digital. Pour les clients et fournisseurs que tu notes, tu es responsable de ce que tu écris, et Kete le garde pour toi.'],
      ['Sans compte', 'Ton carnet reste sur ton téléphone. Rien n’est envoyé à nos serveurs.'],
      [
        'Avec un compte, nous gardons',
        '- Ton prénom, ton adresse e-mail et ta langue, pour ouvrir ton compte et t’envoyer le code d’un nouveau mot de passe.',
        '- L’empreinte de ton mot de passe, jamais le mot de passe lui-même.',
        '- La version des conditions acceptée et sa date.',
        '- L’empreinte de chaque connexion, 180 jours au plus, et celle du code de réinitialisation, valable 30 minutes.',
        '- Ton carnet : activités, articles, gestes, contacts, commandes, notes et photos.',
        '- Le jour de ta dernière utilisation et le nombre de demandes d’aide automatique du mois.',
      ],
      [
        'L’aide automatique',
        'Elle marche seulement avec un compte. Quand tu parles, photographies un reçu ou écris une phrase que le téléphone ne comprend pas seul, elle est envoyée à OpenAI avec les noms de tes activités, articles, contacts et caisses, et les prix de tes articles. Ni tes soldes, ni les numéros de téléphone, ni tes anciens gestes ne sont joints. Nous ne gardons ni l’enregistrement ni la photo envoyée pour lecture. Tu peux toujours noter avec les boutons.',
      ],
      ['Qui voit ton carnet', 'Toi, et les personnes que tu invites, sur les activités que tu choisis. L’administration du service voit seulement des nombres, comme le total de comptes. Nous ne vendons aucune donnée et n’affichons aucune publicité.'],
      ['À qui c’est confié', 'Neon garde la base à Francfort. Contabo fait tourner le serveur en Allemagne. Resend envoie les e-mails. OpenAI lit ce que tu lui envoies avec l’aide automatique. Certains de ces prestataires sont aux États-Unis.'],
      ['Combien de temps', 'Tant que ton compte existe. Quand tu supprimes ton compte, ton carnet est effacé de notre base tout de suite ; les copies techniques de la base disparaissent ensuite d’elles-mêmes. Un élément supprimé dans le carnet reste marqué comme supprimé pour prévenir tes autres appareils.'],
      ['Tes droits', 'Tu peux tout exporter, corriger et supprimer dans l’application. Pour toute autre demande, écris à contact@kete.digital. Tu peux aussi saisir l’autorité de protection des données de ton pays.'],
      ['Cookies', 'Asakim n’utilise aucun cookie de suivi. La version web range ton carnet et ta connexion dans la mémoire de ton navigateur, car elle en a besoin pour marcher.'],
    ],
  },
};

export const en: Texts = {
  notice: {
    title: 'Legal notice',
    parts: [
      ['Publisher', 'Asakim is an app published by Kete (kete.digital), an independent business.', 'Contact: contact@kete.digital'],
      [
        'Hosts and providers',
        '- Database: Neon, Inc., in a data centre in Frankfurt, Germany (European Union).',
        '- Application server: Contabo GmbH, Aschauer Straße 32a, 81549 Munich, Germany.',
        '- Email delivery: Resend, Inc.',
        '- Reading of sentences, voice and receipts: OpenAI.',
      ],
      ['Ownership', 'The Asakim name, texts and interface belong to Kete. What you write in your ledger belongs to you.'],
      ['Report a problem', 'Write to contact@kete.digital and describe what you saw.'],
    ],
  },
  terms: {
    title: 'Terms of use',
    parts: [
      [
        'The service',
        'Asakim is a ledger to follow one or several businesses: sales, expenses, debts, orders, stock. It is being built and still changes. No payment is asked today.',
        'Asakim is not official accounting and does not move money: it remembers what you write and does the calculations.',
      ],
      ['With or without an account', 'You can use it without an account: your ledger then stays only on your phone. With an account, it is also saved on our servers.'],
      ['Your account', 'It is personal. Keep your password to yourself. If someone knows it, change it with “Forgot password”.'],
      ['People you write down', 'When you write the name or number of a customer, keep only what your business needs, and follow the rules of your country.'],
      ['People you invite', 'You choose the businesses they see and their role. You can remove their access at any time.'],
      ['Automatic help', 'It can be wrong. Nothing is saved without your approval: check the amount before writing it.'],
      ['What is forbidden', 'Using Asakim for an illegal activity, to harm someone or to attack the service.'],
      ['Availability and liability', 'Kete does its best to keep the service running, without being able to guarantee it. Remember to save your ledger to a file. Kete is liable for direct damage caused by a proven breach of its obligations, not for indirect damage.'],
      ['Ending', 'You can delete your account yourself in “Me”. Kete may close an account used against these rules, after warning you when possible.'],
      ['Applicable law', 'The law of the country where Kete operates applies, subject to the mandatory rules of your country. In a disagreement, we first look for a friendly solution for 30 days.'],
    ],
  },
  privacy: {
    title: 'Privacy and cookies',
    parts: [
      ['Who is responsible', 'Kete, contact@kete.digital. For the customers and suppliers you write down, you are responsible for what you write, and Kete keeps it for you.'],
      ['Without an account', 'Your ledger stays on your phone. Nothing is sent to our servers.'],
      [
        'With an account, we keep',
        '- Your first name, email address and language, to open your account and send you the code for a new password.',
        '- A fingerprint of your password, never the password itself.',
        '- The version of the terms you accepted, and its date.',
        '- A fingerprint of each session, 180 days at most, and of the reset code, valid for 30 minutes.',
        '- Your ledger: businesses, items, gestures, contacts, orders, notes and photos.',
        '- The day you last used it and the number of automatic help requests this month.',
      ],
      [
        'Automatic help',
        'It only works with an account. When you speak, photograph a receipt or type a sentence the phone cannot read alone, it is sent to OpenAI with the names of your businesses, items, contacts and money boxes, and the prices of your items. Your balances, phone numbers and past gestures are not included. We keep neither the recording nor the photo sent for reading. You can always write with the buttons.',
      ],
      ['Who sees your ledger', 'You, and the people you invite, for the businesses you choose. The administration of the service only sees counts, such as the total of accounts. We sell no data and show no advertising.'],
      ['Who it is entrusted to', 'Neon keeps the database in Frankfurt. Contabo runs the server in Germany. Resend sends the emails. OpenAI reads what you send with automatic help. Some of these providers are in the United States.'],
      ['How long', 'As long as your account exists. When you delete your account, your ledger is erased from our database right away; technical copies of the database then expire by themselves. An item deleted in the ledger stays marked as deleted to tell your other devices.'],
      ['Your rights', 'You can export, correct and delete everything in the app. For any other request, write to contact@kete.digital. You can also contact the data protection authority of your country.'],
      ['Cookies', 'Asakim uses no tracking cookie. The web version keeps your ledger and your session in the memory of your browser, because it needs them to work.'],
    ],
  },
};
