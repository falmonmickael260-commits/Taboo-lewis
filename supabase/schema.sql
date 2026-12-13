-- TABOO LIVE — Supabase production-oriented schema
-- Dashboard > Authentication > Providers > enable Anonymous Sign-Ins.
-- Then run this file in SQL Editor.

create extension if not exists pgcrypto;

drop table if exists public.players cascade;
drop table if exists public.rooms cascade;
drop table if exists public.cards cascade;

create table public.cards (
  id integer primary key,
  word text not null,
  forbidden text[] not null check (cardinality(forbidden)=5),
  category text not null default 'Général'
);

create table public.rooms (
  id uuid primary key default gen_random_uuid(),
  code text unique not null check (code ~ '^[A-Z0-9]{6}$'),
  host_player_id uuid,
  status text not null default 'lobby' check (status in ('lobby','playing','finished')),
  current_team text not null default 'A' check (current_team in ('A','B')),
  current_card_id integer references public.cards(id),
  used_card_ids integer[] not null default '{}',
  score_a integer not null default 0 check (score_a >= 0),
  score_b integer not null default 0 check (score_b >= 0),
  turn_ends_at timestamptz,
  turn_number integer not null default 0,
  guesser_id uuid,
  referee_id uuid,
  created_at timestamptz not null default now()
);

create table public.players (
  id uuid primary key,
  room_id uuid not null references public.rooms(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 24),
  team text not null check (team in ('A','B')),
  role text not null default 'player' check (role in ('guesser','referee','player')),
  connected boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.rooms add constraint rooms_host_fk foreign key (host_player_id) references public.players(id) on delete set null;
alter table public.rooms add constraint rooms_guesser_fk foreign key (guesser_id) references public.players(id) on delete set null;
alter table public.rooms add constraint rooms_referee_fk foreign key (referee_id) references public.players(id) on delete set null;
create index players_room_idx on public.players(room_id);
create index rooms_code_idx on public.rooms(code);
insert into public.cards(id,word,forbidden,category) values
(1,'TIANA',array['restaurant','grenouille','robe','verte','cuisine'],'Films'),
(2,'MERLIN',array['magicien','barbe','épée','chapeau','roi'],'Films'),
(3,'URSULA',array['tentacules','voix','méchante','mer','violette'],'Films'),
(4,'JAFAR',array['serpent','palais','perroquet','sorcier','lampe'],'Films'),
(5,'KRISTOFF',array['glace','traîneau','renne','blond','montagne'],'Films'),
(6,'MAUI',array['crochet','tatouages','île','océan','héros'],'Films'),
(7,'MIRABEL',array['lunettes','famille','maison','robe','Colombie'],'Films'),
(8,'HERCULE',array['force','Grèce','dieux','héros','muscles'],'Films'),
(9,'RÉMY',array['cuisine','Paris','fromage','chef','petit'],'Films'),
(10,'GARFIELD',array['chat','orange','lasagnes','paresseux','lundi'],'Films'),
(11,'SNOOPY',array['chien','blanc','niche','dessin','noir'],'Films'),
(12,'OBÉLIX',array['menhir','gros','potion','moustache','rayures'],'Films'),
(13,'IDÉFIX',array['chien','blanc','petit','Gaulois','arbre'],'Films'),
(14,'PANORAMIX',array['potion','barbe','druide','village','chaudron'],'Films'),
(15,'MILOU',array['chien','blanc','reporter','petit','aventure'],'Films'),
(16,'SCHTROUMPF',array['bleu','petit','champignon','village','bonnet'],'Films'),
(17,'GARGAMEL',array['sorcier','chat','bleu','méchant','forêt'],'Films'),
(18,'PIKACHU',array['jaune','électricité','oreilles','éclair','souris'],'Films'),
(19,'POKÉMON',array['attraper','monstre','boule','combat','dessin'],'Films'),
(20,'MARIO',array['plombier','rouge','moustache','princesse','tuyau'],'Films'),
(21,'LUIGI',array['vert','frère','plombier','moustache','casquette'],'Films'),
(22,'PEACH',array['rose','princesse','château','champignon','couronne'],'Films'),
(23,'SONIC',array['bleu','rapide','hérisson','courir','anneaux'],'Films'),
(24,'HULK',array['vert','colère','géant','muscles','fort'],'Films'),
(25,'THOR',array['marteau','éclair','dieu','cape','blond'],'Films'),
(26,'YODA',array['vert','oreilles','petit','maître','espace'],'Films'),
(27,'VADOR',array['noir','casque','respiration','père','espace'],'Films'),
(28,'HARRY',array['lunettes','sorcier','cicatrice','école','magie'],'Films'),
(29,'HERMIONE',array['livres','magie','école','amie','intelligente'],'Films'),
(30,'POUDLARD',array['école','magie','château','train','élèves'],'Films'),
(31,'DOBBY',array['chaussette','elfe','oreilles','libre','maison'],'Films'),
(32,'VOLDEMORT',array['méchant','nez','magie','serpent','nom'],'Films'),
(33,'BARBIE',array['rose','poupée','blonde','maison','voiture'],'Films'),
(34,'GRU',array['méchant','lune','nez','jaune','filles'],'Films'),
(35,'FIONA',array['princesse','verte','tour','ogre','rousse'],'Films'),
(36,'MADAGASCAR',array['zoo','île','lion','girafe','animaux'],'Films'),
(37,'PADDINGTON',array['ours','chapeau','manteau','Londres','marmelade'],'Films'),
(38,'PEPPA',array['cochon','rose','boue','George','dessin'],'Films'),
(39,'DORA',array['voyage','carte','singe','sac','explorer'],'Films'),
(40,'SCOOBY',array['chien','peur','fantômes','mystère','biscuits'],'Films'),
(41,'NINJA',array['masque','noir','Japon','discret','combat'],'Films'),
(42,'COWBOY',array['cheval','chapeau','bottes','ranch','ouest'],'Films'),
(43,'CHEVALIER',array['armure','château','épée','roi','bouclier'],'Films'),
(44,'PRINCE',array['couronne','château','roi','fils','mariage'],'Films'),
(45,'ROI',array['couronne','trône','reine','royaume','château'],'Films'),
(46,'REINE',array['couronne','château','trône','femme','royaume'],'Films'),
(47,'SOLDAT',array['armée','uniforme','guerre','marcher','casque'],'Films'),
(48,'MAGICIEN',array['chapeau','lapin','spectacle','tour','baguette'],'Films'),
(49,'LUTIN',array['Noël','petit','cadeau','bonnet','vert'],'Films'),
(50,'GÉANT',array['grand','énorme','conte','haut','petit'],'Films'),
(51,'NAIN',array['petit','barbe','mine','sept','forêt'],'Films'),
(52,'OGRE',array['monstre','manger','enfants','conte','gros'],'Films'),
(53,'ELFE',array['oreilles','forêt','magie','pointues','Noël'],'Films'),
(54,'TROLL',array['pont','monstre','grotte','laid','conte'],'Films'),
(55,'DIABLE',array['rouge','cornes','enfer','queue','feu'],'Films'),
(56,'ANGE',array['blanc','ailes','ciel','nuage','auréole'],'Films'),
(57,'SQUELETTE',array['os','blanc','mort','Halloween','corps'],'Films'),
(58,'ÉPOUVANTAIL',array['paille','oiseaux','champ','chapeau','peur'],'Films'),
(59,'ALIEN',array['espace','planète','vert','soucoupe','Terre'],'Films'),
(60,'DÉTECTIVE',array['enquête','loupe','indice','mystère','police'],'Films'),
(61,'VOLEUR',array['argent','prendre','police','banque','prison'],'Films'),
(62,'APPLAUDIR',array['mains','bravo','public','spectacle','taper'],'Général'),
(63,'SIFFLER',array['bouche','lèvres','bruit','arbitre','mélodie'],'Général'),
(64,'SOUFFLER',array['bougies','bouche','air','vent','anniversaire'],'Général'),
(65,'RESPIRER',array['air','nez','poumons','bouche','vivre'],'Général'),
(66,'TOUSSER',array['gorge','malade','bruit','rhume','bouche'],'Général'),
(67,'AVALER',array['gorge','manger','bouche','boire','descendre'],'Général'),
(68,'MÂCHER',array['dents','bouche','manger','chewing-gum','nourriture'],'Général'),
(69,'CROQUER',array['dents','pomme','mordre','dur','manger'],'Général'),
(70,'LÉCHER',array['langue','glace','bouche','chien','goûter'],'Général'),
(71,'GOÛTER',array['manger','saveur','essayer','langue','sucre'],'Général'),
(72,'ÉCOUTER',array['oreilles','musique','entendre','son','attention'],'Général'),
(73,'REGARDER',array['yeux','voir','film','écran','télévision'],'Général'),
(74,'OUBLIER',array['mémoire','souvenir','tête','perdre','nom'],'Général'),
(75,'CHERCHER',array['trouver','perdu','lunettes','partout','objet'],'Général'),
(76,'COMPTER',array['chiffres','doigts','nombres','calculer','dix'],'Général'),
(77,'CHUCHOTER',array['doucement','oreille','parler','secret','voix'],'Général'),
(78,'CRIER',array['fort','voix','bruit','hurler','colère'],'Général'),
(79,'PARLER',array['voix','bouche','dire','mots','langue'],'Général'),
(80,'APPELER',array['téléphone','prénom','numéro','voix','venir'],'Général'),
(81,'SALUER',array['bonjour','main','signe','revoir','arrivée'],'Général'),
(82,'OFFRIR',array['cadeau','anniversaire','donner','fleurs','surprise'],'Général'),
(83,'ENVOYER',array['message','lettre','poste','colis','partir'],'Général'),
(84,'ACHETER',array['magasin','argent','payer','prix','courses'],'Général'),
(85,'PAYER',array['argent','caisse','carte','prix','achat'],'Général'),
(86,'VENDRE',array['argent','magasin','client','prix','objet'],'Général'),
(87,'GAGNER',array['perdre','victoire','premier','jeu','prix'],'Général'),
(88,'PERDRE',array['trouver','gagner','dernier','jeu','objet'],'Général'),
(89,'CACHER',array['trouver','secret','derrière','chercher','yeux'],'Général'),
(90,'ATTRAPER',array['prendre','mains','ballon','lancer','saisir'],'Général'),
(91,'LANCER',array['jeter','balle','loin','bras','cible'],'Général'),
(92,'POUSSER',array['tirer','porte','mains','avancer','fort'],'Général'),
(93,'SOULEVER',array['lourd','haut','bras','force','poids'],'Général'),
(94,'TOMBER',array['sol','mal','glisser','terre','genoux'],'Général'),
(95,'GLISSER',array['glace','tomber','neige','sol','savon'],'Général'),
(96,'MARCHER',array['pieds','avancer','courir','jambes','promenade'],'Général'),
(97,'RAMPER',array['ventre','sol','serpent','bébé','avancer'],'Général'),
(98,'GRIMPER',array['arbre','haut','monter','mains','mur'],'Général'),
(99,'MONTER',array['haut','escalier','descendre','étage','échelle'],'Général'),
(100,'DESCENDRE',array['bas','escalier','étage','ascenseur','pente'],'Général'),
(101,'TOURNER',array['rond','droite','gauche','volant','cercle'],'Général'),
(102,'RECULER',array['arrière','avancer','voiture','pas','marche'],'Général'),
(103,'AVANCER',array['devant','marcher','reculer','pas','chemin'],'Général'),
(104,'VOLER',array['ailes','ciel','oiseau','avion','air'],'Général'),
(105,'PLONGER',array['piscine','tête','sauter','eau','profondeur'],'Général'),
(106,'FLOTTER',array['eau','surface','bateau','couler','léger'],'Général'),
(107,'PÉDALER',array['vélo','pieds','roues','jambes','avancer'],'Général'),
(108,'CONDUIRE',array['voiture','volant','permis','route','moteur'],'Général'),
(109,'FREINER',array['voiture','arrêter','vitesse','ralentir','pédale'],'Général'),
(110,'GARER',array['voiture','place','parking','rue','stationner'],'Général'),
(111,'DÉMARRER',array['moteur','voiture','commencer','clé','bouton'],'Général'),
(112,'ENTRER',array['porte','sortir','maison','dedans','ouvrir'],'Général'),
(113,'SORTIR',array['dehors','entrer','porte','maison','amis'],'Général'),
(114,'OUVRIR',array['fermer','porte','clé','boîte','fenêtre'],'Général'),
(115,'FERMER',array['porte','ouvrir','clé','yeux','fenêtre'],'Général'),
(116,'FRAPPER',array['porte','main','coup','bruit','entrer'],'Général'),
(117,'SONNER',array['cloche','porte','bruit','bouton','visite'],'Général'),
(118,'ATTENDRE',array['temps','queue','patience','bus','retard'],'Général'),
(119,'TRAVERSER',array['rue','route','côté','passage','piéton'],'Général'),
(120,'CONSTRUIRE',array['maison','briques','bâtir','mur','chantier'],'Général'),
(121,'CASSER',array['verre','tomber','morceaux','fragile','briser'],'Général'),
(122,'RÉPARER',array['cassé','outils','panne','voiture','remettre'],'Général'),
(123,'COLLER',array['papier','fixer','ensemble','ruban','scotch'],'Général'),
(124,'COUPER',array['ciseaux','couteau','morceaux','papier','cheveux'],'Général'),
(125,'PLIER',array['papier','deux','feuille','vêtements','coin'],'Général'),
(126,'DÉCHIRER',array['papier','morceaux','feuille','trou','tirer'],'Général'),
(127,'EFFACER',array['gomme','tableau','erreur','enlever','crayon'],'Général'),
(128,'PEINDRE',array['couleur','pinceau','mur','tableau','artiste'],'Général'),
(129,'COLORIER',array['dessin','crayons','couleur','enfant','remplir'],'Général'),
(130,'PHOTOGRAPHIER',array['image','appareil','souvenir','sourire','téléphone'],'Général'),
(131,'FILMER',array['vidéo','caméra','scène','écran','téléphone'],'Général'),
(132,'IMPRIMER',array['papier','ordinateur','feuille','encre','document'],'Général'),
(133,'BRANCHER',array['prise','câble','courant','appareil','électricité'],'Général'),
(134,'ALLUMER',array['lumière','feu','bouton','lampe','éteindre'],'Général'),
(135,'ÉTEINDRE',array['lumière','feu','bouton','dormir','lampe'],'Général'),
(136,'CHARGER',array['téléphone','batterie','câble','prise','énergie'],'Général'),
(137,'LAVER',array['eau','savon','sale','propre','mains'],'Général'),
(138,'NETTOYER',array['ménage','propre','sale','éponge','maison'],'Général'),
(139,'RANGER',array['chambre','place','ordre','affaires','jouets'],'Général'),
(140,'BALAYER',array['sol','poussière','ménage','cuisine','manche'],'Général'),
(141,'ESSUYER',array['serviette','sec','mains','eau','chiffon'],'Général'),
(142,'SÉCHER',array['linge','soleil','eau','mouillé','cheveux'],'Général'),
(143,'REPASSER',array['fer','linge','vêtements','plis','chemise'],'Général'),
(144,'COUDRE',array['fil','aiguille','tissu','trou','bouton'],'Général'),
(145,'TRICOTER',array['laine','aiguilles','pull','écharpe','maille'],'Général'),
(146,'HABILLER',array['vêtements','matin','pantalon','mettre','robe'],'Général'),
(147,'RASER',array['barbe','poils','mousse','visage','enlever'],'Général'),
(148,'GRATTER',array['peau','ongles','moustique','dos','main'],'Général'),
(149,'PIQUER',array['moustique','aiguille','abeille','peau','mal'],'Général'),
(150,'SOIGNER',array['médecin','malade','blessure','médicament','hôpital'],'Général'),
(151,'TREMBLER',array['froid','peur','bouger','mains','corps'],'Général'),
(152,'TRANSPIRER',array['chaud','sport','sueur','courir','eau'],'Général'),
(153,'BRONZER',array['soleil','plage','peau','été','marron'],'Général'),
(154,'BRÛLER',array['feu','chaud','flamme','peau','mal'],'Général'),
(155,'GELER',array['froid','glace','hiver','eau','zéro'],'Général'),
(156,'FONDRE',array['glace','chaleur','chocolat','soleil','liquide'],'Général'),
(157,'CUIRE',array['four','feu','casserole','gâteau','viande'],'Général'),
(158,'MÉLANGER',array['cuillère','tourner','ingrédients','bol','pâte'],'Général'),
(159,'VERSER',array['liquide','verre','bouteille','eau','remplir'],'Général'),
(160,'ÉPLUCHER',array['peau','légume','fruit','pomme','couteau'],'Général'),
(161,'PRESSER',array['jus','orange','citron','mains','fruit'],'Général'),
(162,'TARTINER',array['pain','beurre','confiture','couteau','matin'],'Général'),
(163,'ARROSER',array['eau','plantes','jardin','fleurs','tuyau'],'Général'),
(164,'PLANTER',array['terre','graines','jardin','arbre','pousser'],'Général'),
(165,'CUEILLIR',array['fleurs','prendre','fruits','arbre','panier'],'Général'),
(166,'CREUSER',array['trou','pelle','terre','sable','jardin'],'Général'),
(167,'ENTERRER',array['pelle','trou','cacher','trésor','sable'],'Général'),
(168,'TONDRE',array['gazon','herbe','couper','jardin','machine'],'Général'),
(169,'PROMENER',array['chien','laisse','parc','marcher','dehors'],'Général'),
(170,'CARESSER',array['chat','main','doux','chien','poils'],'Général'),
(171,'NOURRIR',array['manger','animaux','bébé','donner','faim'],'Général'),
(172,'ADOPTER',array['chien','chat','famille','refuge','animal'],'Général'),
(173,'PÊCHER',array['poisson','canne','rivière','eau','attraper'],'Général'),
(174,'CHASSER',array['forêt','animal','attraper','courir','lapin'],'Général'),
(175,'ENCOURAGER',array['bravo','équipe','crier','soutenir','public'],'Général'),
(176,'FÊTER',array['anniversaire','amis','musique','gâteau','danser'],'Général'),
(177,'INVITER',array['amis','maison','fête','venir','anniversaire'],'Général'),
(178,'EMBRASSER',array['bisous','lèvres','amour','joue','bouche'],'Général'),
(179,'PUNIR',array['enfant','bêtise','parents','chambre','interdit'],'Général'),
(180,'PROTÉGER',array['danger','sécurité','casque','abri','couvrir'],'Général'),
(181,'SAUVER',array['danger','vie','pompier','aider','secours'],'Général'),
(182,'FUIR',array['courir','danger','peur','partir','vite'],'Général'),
(183,'SURVEILLER',array['regarder','attention','enfants','école','garder'],'Général'),
(184,'DÉCORER',array['Noël','sapin','maison','joli','fête'],'Général'),
(185,'SERVIR',array['table','restaurant','repas','donner','assiette'],'Général'),
(186,'CHOU',array['vert','feuilles','légume','rond','soupe'],'Nourriture'),
(187,'POIREAU',array['vert','blanc','soupe','long','légume'],'Nourriture'),
(188,'RADIS',array['rose','blanc','croquant','beurre','petit'],'Nourriture'),
(189,'AUBERGINE',array['violet','légume','long','cuisine','peau'],'Nourriture'),
(190,'BETTERAVE',array['rouge','salade','violet','terre','légume'],'Nourriture'),
(191,'ÉPINARDS',array['verts','Popeye','force','feuilles','légumes'],'Nourriture'),
(192,'POIVRON',array['rouge','vert','jaune','légume','cuisine'],'Nourriture'),
(193,'PIMENT',array['rouge','fort','bouche','brûle','épice'],'Nourriture'),
(194,'PERSIL',array['vert','feuilles','cuisine','herbe','bouquet'],'Nourriture'),
(195,'BASILIC',array['feuilles','vertes','tomate','Italie','plante'],'Nourriture'),
(196,'CANNELLE',array['épice','marron','poudre','Noël','pomme'],'Nourriture'),
(197,'CACAHUÈTE',array['apéro','sel','coque','singe','beurre'],'Nourriture'),
(198,'PISTACHE',array['vert','coque','glace','apéro','sel'],'Nourriture'),
(199,'CHÂTAIGNE',array['marron','forêt','automne','chaud','piques'],'Nourriture'),
(200,'PRUNE',array['violet','noyau','fruit','arbre','jus'],'Nourriture'),
(201,'MYRTILLE',array['petite','bleue','fruit','forêt','confiture'],'Nourriture'),
(202,'MÛRE',array['noire','fruit','buisson','confiture','épines'],'Nourriture'),
(203,'CLÉMENTINE',array['orange','petite','hiver','fruit','quartiers'],'Nourriture'),
(204,'PAMPLEMOUSSE',array['agrume','rose','jus','amer','gros'],'Nourriture'),
(205,'FIGUE',array['fruit','violet','graines','arbre','confiture'],'Nourriture'),
(206,'DATTE',array['palmier','fruit','marron','sucre','sèche'],'Nourriture'),
(207,'CACAO',array['poudre','chocolat','lait','chaud','marron'],'Nourriture'),
(208,'CHOCOLATINE',array['pain','pâte','matin','boulangerie','goûter'],'Nourriture'),
(209,'MUFFIN',array['gâteau','petit','chocolat','pépites','papier'],'Nourriture'),
(210,'BROWNIE',array['chocolat','carré','gâteau','noix','américain'],'Nourriture'),
(211,'MADELEINE',array['bosse','gâteau','goûter','petit','beurre'],'Nourriture'),
(212,'MERINGUE',array['blanc','sucre','œufs','four','légère'],'Nourriture'),
(213,'FLAN',array['dessert','jaune','caramel','part','lait'],'Nourriture'),
(214,'TIRAMISU',array['café','dessert','Italie','crème','biscuits'],'Nourriture'),
(215,'SORBET',array['fruit','glace','été','boule','froid'],'Nourriture'),
(216,'CHANTILLY',array['crème','blanche','fraise','bombe','dessert'],'Nourriture'),
(217,'GUIMAUVE',array['rose','blanc','bonbon','feu','mou'],'Nourriture'),
(218,'RÉGLISSE',array['noir','bonbon','rouleau','goût','spirale'],'Nourriture'),
(219,'CARAMBAR',array['caramel','blague','bonbon','papier','long'],'Nourriture'),
(220,'NUTELLA',array['chocolat','noisettes','pain','pot','crêpe'],'Nourriture'),
(221,'KINDER',array['chocolat','surprise','jouet','enfant','lait'],'Nourriture'),
(222,'HARIBO',array['bonbon','fraise','enfant','sucre','paquet'],'Nourriture'),
(223,'OREO',array['biscuit','noir','blanc','lait','crème'],'Nourriture'),
(224,'COCA',array['bulles','rouge','soda','bouteille','sucre'],'Nourriture'),
(225,'GRENADINE',array['rouge','sirop','eau','fruit','rose'],'Nourriture'),
(226,'SMOOTHIE',array['fruit','boire','mixeur','frais','épais'],'Nourriture'),
(227,'MILKSHAKE',array['lait','glace','paille','boire','vanille'],'Nourriture'),
(228,'PAILLE',array['verre','boire','aspirer','plastique','jus'],'Nourriture'),
(229,'CROÛTON',array['pain','soupe','dur','petit','salade'],'Nourriture'),
(230,'BRETZEL',array['Alsace','sel','apéro','nœud','pain'],'Nourriture'),
(231,'PANCAKE',array['crêpe','épais','sirop','matin','américain'],'Nourriture'),
(232,'BAGEL',array['pain','rond','trou','sandwich','fromage'],'Nourriture'),
(233,'RAVIOLI',array['pâtes','viande','farce','tomate','carré'],'Nourriture'),
(234,'NOUILLES',array['pâtes','Chine','baguettes','soupe','longues'],'Nourriture'),
(235,'SEMOULE',array['couscous','grains','blé','petits','eau'],'Nourriture'),
(236,'LENTILLES',array['vertes','saucisse','graines','plat','légumes'],'Nourriture'),
(237,'BOULETTE',array['viande','ronde','sauce','tomate','pâtes'],'Nourriture'),
(238,'SAUCISSON',array['apéro','sec','cochon','tranches','couteau'],'Nourriture'),
(239,'LARDONS',array['petits','porc','fumés','pâtes','quiche'],'Nourriture'),
(240,'HUÎTRE',array['coquillage','Noël','citron','mer','ouvrir'],'Nourriture'),
(241,'MOULE',array['coquille','frites','mer','noire','casserole'],'Nourriture'),
(242,'SARDINE',array['poisson','boîte','huile','petite','mer'],'Nourriture'),
(243,'CABILLAUD',array['poisson','blanc','mer','filet','cuisine'],'Nourriture'),
(244,'BŒUF',array['viande','vache','steak','rouge','manger'],'Nourriture'),
(245,'MAGRET',array['canard','viande','rose','gras','cuire'],'Nourriture'),
(246,'CAMEMBERT',array['fromage','rond','odeur','boîte','Normandie'],'Nourriture'),
(247,'GRUYÈRE',array['fromage','trous','râpé','pâtes','souris'],'Nourriture'),
(248,'MOZZARELLA',array['fromage','blanc','pizza','tomate','boule'],'Nourriture'),
(249,'PARMESAN',array['fromage','pâtes','Italie','râpé','dur'],'Nourriture'),
(250,'BARBECUE',array['été','jardin','griller','viande','charbon'],'Nourriture'),
(251,'APÉRITIF',array['chips','amis','boire','avant','repas'],'Nourriture'),
(252,'DÉJEUNER',array['midi','repas','manger','matin','table'],'Nourriture'),
(253,'DÎNER',array['soir','repas','manger','famille','table'],'Nourriture'),
(254,'DESSERT',array['sucre','gâteau','repas','fin','glace'],'Nourriture'),
(255,'ENTRÉE',array['repas','début','salade','plat','porte'],'Nourriture'),
(256,'BUFFET',array['table','plats','servir','fête','choix'],'Nourriture'),
(257,'MENU',array['restaurant','carte','prix','plat','choix'],'Nourriture'),
(258,'RECETTE',array['cuisine','ingrédients','livre','gâteau','étapes'],'Nourriture'),
(259,'SALADIER',array['bol','grand','mélanger','cuisine','verre'],'Objets'),
(260,'FOUET',array['cuisine','battre','œufs','crème','mélange'],'Objets'),
(261,'LOUCHE',array['soupe','servir','cuillère','grande','manche'],'Objets'),
(262,'ROULEAU',array['pâte','bois','étaler','cuisine','tourner'],'Objets'),
(263,'COUVERCLE',array['fermer','casserole','dessus','boîte','cuisine'],'Objets'),
(264,'BOUCHON',array['bouteille','ouvrir','liège','fermer','vin'],'Objets'),
(265,'CAPSULE',array['bouteille','métal','bière','café','ouvrir'],'Objets'),
(266,'MUG',array['tasse','café','anse','chaud','boire'],'Objets'),
(267,'NAPPE',array['table','tissu','repas','couvrir','taches'],'Objets'),
(268,'TORCHON',array['cuisine','sécher','vaisselle','tissu','mains'],'Objets'),
(269,'TABLIER',array['cuisine','vêtements','taches','porter','chef'],'Objets'),
(270,'BASSINE',array['eau','plastique','linge','laver','récipient'],'Objets'),
(271,'PEIGNOIR',array['bain','douche','sortir','serviette','porter'],'Objets'),
(272,'PANTOUFLE',array['maison','pied','chaussure','chaud','intérieur'],'Objets'),
(273,'BAVOIR',array['bébé','repas','cou','tache','manger'],'Objets'),
(274,'TÉTINE',array['bébé','bouche','sucer','pleurer','dormir'],'Objets'),
(275,'BIBERON',array['bébé','lait','boire','chaud','nuit'],'Objets'),
(276,'COUCHE',array['bébé','changer','odeur','propre','culotte'],'Objets'),
(277,'POUSSETTE',array['bébé','roues','promenade','pousser','enfant'],'Objets'),
(278,'BERCEAU',array['bébé','lit','dormir','petit','balancer'],'Objets'),
(279,'DOUDOU',array['enfant','dormir','peluche','doux','câlin'],'Objets'),
(280,'HOCHET',array['bébé','bruit','secouer','jouet','main'],'Objets'),
(281,'RUBAN',array['cadeau','nœud','tissu','couleur','cheveux'],'Objets'),
(282,'ÉLASTIQUE',array['cheveux','attacher','tirer','souple','bracelet'],'Objets'),
(283,'BARRETTE',array['cheveux','fille','attacher','pince','tête'],'Objets'),
(284,'BOUCLE',array['oreilles','bijou','cheveux','rond','or'],'Objets'),
(285,'COURONNE',array['roi','tête','or','reine','princesse'],'Objets'),
(286,'DIADÈME',array['princesse','tête','bijou','brillant','cheveux'],'Objets'),
(287,'CAPE',array['héros','dos','rouge','voler','tissu'],'Objets'),
(288,'CRAVATE',array['cou','chemise','costume','nœud','travail'],'Objets'),
(289,'CAPUCHE',array['pluie','tête','veste','cacher','manteau'],'Objets'),
(290,'SALOPETTE',array['bretelles','pantalon','jean','bleu','bébé'],'Objets'),
(291,'SURVÊTEMENT',array['sport','jogging','pantalon','veste','confort'],'Objets'),
(292,'TALON',array['chaussure','haut','pied','marcher','femme'],'Objets'),
(293,'LACETS',array['chaussures','nouer','nœud','serrer','pieds'],'Objets'),
(294,'SEMELLE',array['chaussure','dessous','pied','marcher','sol'],'Objets'),
(295,'TRINGLE',array['rideau','fenêtre','barre','accrocher','métal'],'Objets'),
(296,'VOLET',array['fenêtre','fermer','nuit','lumière','maison'],'Objets'),
(297,'POIGNÉE',array['porte','main','ouvrir','tourner','fermer'],'Objets'),
(298,'SERRURE',array['clé','porte','fermer','ouvrir','trou'],'Objets'),
(299,'INTERRUPTEUR',array['lumière','mur','bouton','allumer','éteindre'],'Objets'),
(300,'PRISE',array['courant','mur','électrique','brancher','câble'],'Objets'),
(301,'RALLONGE',array['câble','prise','électricité','brancher','fil'],'Objets'),
(302,'PILE',array['énergie','télécommande','jouet','batterie','changer'],'Objets'),
(303,'TORCHE',array['lampe','nuit','lumière','main','éclairer'],'Objets'),
(304,'BRIQUET',array['feu','flamme','poche','gaz','allumer'],'Objets'),
(305,'ALLUMETTE',array['bois','feu','boîte','frotter','flamme'],'Objets'),
(306,'CHEMINÉE',array['feu','bois','salon','fumée','Noël'],'Objets'),
(307,'BÛCHE',array['bois','feu','arbre','Noël','gâteau'],'Objets'),
(308,'BROUETTE',array['jardin','transporter','terre','pousser','outil'],'Objets'),
(309,'RÂTEAU',array['jardin','feuilles','dents','manche','ramasser'],'Objets'),
(310,'PELLE',array['sable','trou','creuser','jardin','manche'],'Objets'),
(311,'TUYAU',array['eau','jardin','arroser','long','robinet'],'Objets'),
(312,'ARROSOIR',array['jardin','eau','fleurs','verser','poignée'],'Objets'),
(313,'POT',array['fleurs','terre','plante','rond','balcon'],'Objets'),
(314,'VASE',array['fleurs','eau','verre','bouquet','table'],'Objets'),
(315,'CENDRIER',array['cigarette','table','fumer','gris','vider'],'Objets'),
(316,'TIRELIRE',array['argent','cochon','pièces','économiser','fente'],'Objets'),
(317,'COFFRE',array['trésor','argent','pirate','boîte','clé'],'Objets'),
(318,'PANIER',array['courses','fruits','anse','porter','osier'],'Objets'),
(319,'CHARIOT',array['courses','magasin','roues','pousser','caisse'],'Objets'),
(320,'TICKET',array['caisse','papier','achat','prix','bus'],'Objets'),
(321,'ÉTIQUETTE',array['prix','vêtement','nom','coller','papier'],'Objets'),
(322,'COLIS',array['poste','paquet','livraison','carton','recevoir'],'Objets'),
(323,'PAQUET',array['cadeau','papier','ouvrir','boîte','surprise'],'Objets'),
(324,'AFFICHE',array['mur','film','publicité','papier','grand'],'Objets'),
(325,'MARQUEUR',array['écrire','tableau','noir','gros','feutre'],'Objets'),
(326,'CRAIE',array['tableau','blanc','école','écrire','poudre'],'Objets'),
(327,'ARDOISE',array['école','écrire','craie','tableau','effacer'],'Objets'),
(328,'CLASSEUR',array['feuilles','école','ranger','anneaux','cours'],'Objets'),
(329,'AGENDA',array['date','devoirs','rendez-vous','école','écrire'],'Objets'),
(330,'CALENDRIER',array['mois','année','jour','date','mur'],'Objets'),
(331,'DICTIONNAIRE',array['mots','chercher','définition','livre','alphabet'],'Objets'),
(332,'MAGAZINE',array['photos','pages','lire','journal','articles'],'Objets'),
(333,'ROMAN',array['livre','histoire','lire','pages','auteur'],'Objets'),
(334,'LETTRE',array['alphabet','courrier','écrire','enveloppe','poste'],'Objets'),
(335,'MOT',array['phrase','lettres','écrire','dire','dictionnaire'],'Objets'),
(336,'PHRASE',array['mots','point','écrire','lire','début'],'Objets'),
(337,'POINT',array['fin','phrase','petit','rond','ligne'],'Objets'),
(338,'CHIFFRE',array['nombre','compter','zéro','calcul','écrire'],'Objets'),
(339,'ZÉRO',array['rien','nombre','rond','note','compter'],'Objets'),
(340,'COUSIN',array['famille','oncle','tante','enfant','parents'],'Général'),
(341,'TANTE',array['famille','sœur','mère','père','cousin'],'Général'),
(342,'ONCLE',array['famille','frère','père','mère','cousin'],'Général'),
(343,'NEVEU',array['fils','frère','sœur','famille','enfant'],'Général'),
(344,'NIÈCE',array['fille','frère','sœur','famille','enfant'],'Général'),
(345,'MAMIE',array['grand-mère','famille','vieille','parents','bisous'],'Général'),
(346,'PAPI',array['grand-père','famille','vieux','parents','barbe'],'Général'),
(347,'JUMEAUX',array['deux','même','naissance','frères','ensemble'],'Général'),
(348,'ADO',array['jeune','école','parents','enfant','âge'],'Général'),
(349,'ADULTE',array['grand','âge','enfant','parents','travail'],'Général'),
(350,'COUPLE',array['deux','amour','ensemble','mariage','amoureux'],'Général'),
(351,'CÉLIBATAIRE',array['seul','couple','amour','mariage','libre'],'Général'),
(352,'MARI',array['homme','femme','époux','alliance','couple'],'Général'),
(353,'ÉPOUSE',array['mariage','mari','femme','alliance','couple'],'Général'),
(354,'INVITÉ',array['fête','anniversaire','venir','maison','repas'],'Général'),
(355,'SURNOM',array['prénom','appeler','petit','ami','drôle'],'Général'),
(356,'ADRESSE',array['maison','rue','numéro','habiter','courrier'],'Général'),
(357,'NUMÉRO',array['téléphone','chiffre','appeler','composer','maison'],'Général'),
(358,'ÂGE',array['années','anniversaire','vieux','jeune','naissance'],'Général'),
(359,'TAILLE',array['mesurer','grand','petit','hauteur','centimètres'],'Général'),
(360,'FRONT',array['tête','yeux','cheveux','visage','haut'],'Général'),
(361,'JOUE',array['visage','rouge','bisou','bouche','ronde'],'Général'),
(362,'MENTON',array['visage','barbe','bouche','bas','mâchoire'],'Général'),
(363,'SOURCIL',array['yeux','poils','visage','épiler','front'],'Général'),
(364,'CIL',array['œil','mascara','poil','paupière','long'],'Général'),
(365,'PAUPIÈRE',array['œil','fermer','dormir','ouvrir','visage'],'Général'),
(366,'LÈVRE',array['bouche','rouge','bisou','sourire','embrasser'],'Général'),
(367,'BARBE',array['poils','menton','homme','raser','visage'],'Général'),
(368,'MOUSTACHE',array['poils','nez','bouche','homme','raser'],'Général'),
(369,'COU',array['tête','écharpe','gorge','collier','corps'],'Général'),
(370,'ÉPAULE',array['bras','tête','corps','sac','côté'],'Général'),
(371,'COUDE',array['bras','plier','table','articulation','main'],'Général'),
(372,'POIGNET',array['main','montre','bracelet','bras','tourner'],'Général'),
(373,'POUCE',array['doigt','main','lever','bébé','sucer'],'Général'),
(374,'INDEX',array['doigt','montrer','main','deuxième','pointer'],'Général'),
(375,'ONGLE',array['doigt','vernis','main','couper','griffer'],'Général'),
(376,'GENOU',array['jambe','plier','tomber','pantalon','blessure'],'Général'),
(377,'CUISSE',array['jambe','genou','haut','poulet','muscle'],'Général'),
(378,'CHEVILLE',array['pied','jambe','tordre','marcher','os'],'Général'),
(379,'ORTEIL',array['pied','doigt','chaussure','cinq','ongle'],'Général'),
(380,'DOS',array['derrière','colonne','sac','mal','corps'],'Général'),
(381,'PEAU',array['corps','soleil','toucher','bronzer','douce'],'Général'),
(382,'MUSCLE',array['force','bras','sport','fort','corps'],'Général'),
(383,'CERVEAU',array['tête','penser','réfléchir','mémoire','idées'],'Général'),
(384,'OS',array['squelette','chien','casser','dur','blanc'],'Général'),
(385,'SANG',array['rouge','corps','blessure','veines','cœur'],'Général'),
(386,'SUEUR',array['chaud','sport','gouttes','effort','odeur'],'Général'),
(387,'SALIVE',array['bouche','langue','eau','cracher','dents'],'Général'),
(388,'BOSSE',array['tête','tomber','coup','front','mal'],'Général'),
(389,'CICATRICE',array['peau','blessure','trace','coupure','marque'],'Général'),
(390,'PLÂTRE',array['bras','cassé','blanc','jambe','hôpital'],'Général'),
(391,'BÉQUILLE',array['marcher','jambe','aide','cassée','bras'],'Général'),
(392,'BULLE',array['savon','air','ronde','éclater','souffler'],'Général'),
(393,'FLAQUE',array['pluie','eau','sauter','sol','bottes'],'Général'),
(394,'BOUE',array['terre','eau','sale','marron','pluie'],'Général'),
(395,'POUSSIÈRE',array['ménage','meuble','gris','aspirateur','sale'],'Général'),
(396,'MIETTE',array['pain','table','petit','morceau','tomber'],'Général'),
(397,'TACHE',array['sale','vêtement','laver','sauce','blanc'],'Général'),
(398,'TROU',array['creuser','terre','vide','pelle','profond'],'Général'),
(399,'RAYURE',array['ligne','zèbre','vêtement','noir','blanc'],'Général'),
(400,'NŒUD',array['lacets','corde','attacher','cadeau','ruban'],'Général');


alter table public.rooms enable row level security;
alter table public.players enable row level security;
alter table public.cards enable row level security;

create policy cards_select on public.cards for select to authenticated using (true);
create policy rooms_select on public.rooms for select to authenticated using (exists (select 1 from public.players p where p.room_id=rooms.id and p.id=auth.uid()) or host_player_id=auth.uid());
create policy rooms_insert on public.rooms for insert to authenticated with check (host_player_id is null);
create policy rooms_update_member on public.rooms for update to authenticated using (exists (select 1 from public.players p where p.room_id=rooms.id and p.id=auth.uid())) with check (true);
create policy players_select on public.players for select to authenticated using (exists (select 1 from public.players me where me.room_id=players.room_id and me.id=auth.uid()) or id=auth.uid());
create policy players_insert on public.players for insert to authenticated with check (auth.uid()=id);
create policy players_update_self on public.players for update to authenticated using (auth.uid()=id) with check (auth.uid()=id);

alter publication supabase_realtime add table public.rooms;
alter publication supabase_realtime add table public.players;

-- Atomic room creation: creates the player first, then assigns host.
create or replace function public.create_room(p_code text, p_name text)
returns public.rooms
language plpgsql
security definer
set search_path=public
as $$
declare r public.rooms; uid uuid := auth.uid();
begin
 if uid is null then raise exception 'Not authenticated'; end if;
 insert into rooms(code) values (upper(p_code)) returning * into r;
 insert into players(id,room_id,name,team) values(uid,r.id,left(trim(p_name),24),'A');
 update rooms set host_player_id=uid where id=r.id returning * into r;
 return r;
end $$;

create or replace function public.join_room(p_code text,p_name text,p_team text)
returns public.players
language plpgsql
security definer
set search_path=public
as $$
declare r public.rooms; p public.players; uid uuid := auth.uid(); n integer;
begin
 if uid is null then raise exception 'Not authenticated'; end if;
 select * into r from rooms where code=upper(p_code) for update;
 if r.id is null then raise exception 'Room introuvable'; end if;
 if r.status <> 'lobby' then raise exception 'La partie a déjà commencé'; end if;
 select count(*) into n from players where room_id=r.id and team=upper(p_team);
 if n >= 4 then raise exception 'Cette équipe est complète'; end if;
 insert into players(id,room_id,name,team) values(uid,r.id,left(trim(p_name),24),upper(p_team))
 on conflict(id) do update set room_id=excluded.room_id,name=excluded.name,team=excluded.team,connected=true
 returning * into p;
 return p;
end $$;

create or replace function public.start_game(p_code text)
returns public.rooms
language plpgsql
security definer
set search_path=public
as $$
declare r public.rooms; a uuid; b uuid; cid integer; uid uuid := auth.uid();
begin
 select * into r from rooms where code=upper(p_code) for update;
 if r.id is null then raise exception 'Room introuvable'; end if;
 if r.host_player_id <> uid then raise exception 'Seul le créateur peut lancer la partie'; end if;
 if (select count(*) from players where room_id=r.id and team='A')=0 or (select count(*) from players where room_id=r.id and team='B')=0 then raise exception 'Une personne minimum par équipe'; end if;
 select id into a from players where room_id=r.id and team='A' order by created_at limit 1;
 select id into b from players where room_id=r.id and team='B' order by created_at limit 1;
 select id into cid from cards order by random() limit 1;
 update rooms set status='playing',current_team='A',current_card_id=cid,used_card_ids=array[cid],score_a=0,score_b=0,turn_ends_at=now()+interval '75 seconds',turn_number=1,guesser_id=a,referee_id=b where id=r.id returning * into r;
 update players set role=case when id=a then 'guesser' when id=b then 'referee' else 'player' end where room_id=r.id;
 return r;
end $$;

create or replace function public.game_action(p_code text,p_action text)
returns public.rooms
language plpgsql
security definer
set search_path=public
as $$
declare r public.rooms; cid integer; uid uuid := auth.uid();
begin
 select * into r from rooms where code=upper(p_code) for update;
 if r.id is null or r.status <> 'playing' then raise exception 'Partie indisponible'; end if;
 if p_action='buzz' and r.referee_id <> uid then raise exception 'Seul l’arbitre peut buzzer'; end if;
 if p_action in ('found','pass') and r.guesser_id <> uid then raise exception 'Seul le joueur qui fait deviner peut agir'; end if;
 select id into cid from cards where not (id = any(r.used_card_ids)) order by random() limit 1;
 if cid is null then select id into cid from cards order by random() limit 1; update rooms set used_card_ids=array[cid] where id=r.id; else update rooms set used_card_ids=array_append(r.used_card_ids,cid) where id=r.id; end if;
 if p_action='found' and r.current_team='A' then update rooms set score_a=score_a+1 where id=r.id; elsif p_action='found' and r.current_team='B' then update rooms set score_b=score_b+1 where id=r.id; end if;
 update rooms set current_card_id=cid returning * into r;
 return r;
end $$;

create or replace function public.end_turn(p_code text)
returns public.rooms
language plpgsql
security definer
set search_path=public
as $$
declare r public.rooms; uid uuid := auth.uid(); next_team text; gid uuid; rid uuid; ids uuid[]; pos integer; i integer;
begin
 select * into r from rooms where code=upper(p_code) for update;
 if r.id is null or r.status <> 'playing' then raise exception 'Partie indisponible'; end if;
 if now() < r.turn_ends_at then raise exception 'Le chrono n’est pas terminé'; end if;
 if not exists(select 1 from players where room_id=r.id and id=uid) then raise exception 'Joueur inconnu'; end if;
 next_team:=case when r.current_team='A' then 'B' else 'A' end;
 select array_agg(id order by created_at) into ids from players where room_id=r.id and team=next_team;
 if ids is null or cardinality(ids)=0 then raise exception 'Équipe vide'; end if;
 pos:=coalesce(array_position(ids,r.guesser_id),0); i:=case when pos=0 or pos=cardinality(ids) then 1 else pos+1 end; gid:=ids[i];
 select id into rid from players where room_id=r.id and team<>next_team order by created_at limit 1;
 update rooms set current_team=next_team,guesser_id=gid,referee_id=rid,turn_number=turn_number+1,turn_ends_at=now()+interval '75 seconds' where id=r.id returning * into r;
 update players set role=case when id=gid then 'guesser' when id=rid then 'referee' else 'player' end where room_id=r.id;
 return r;
end $$;

grant execute on function public.create_room(text,text) to authenticated;
grant execute on function public.join_room(text,text,text) to authenticated;
grant execute on function public.start_game(text) to authenticated;
grant execute on function public.game_action(text,text) to authenticated;
grant execute on function public.end_turn(text) to authenticated;

create or replace function public.get_room_snapshot(p_code text)
returns jsonb
language plpgsql
security definer
set search_path=public
as $$
declare r public.rooms; ps jsonb;
begin
 select * into r from rooms where code=upper(p_code);
 if r.id is null then raise exception 'Room introuvable'; end if;
 select coalesce(jsonb_agg(to_jsonb(p) order by p.created_at),'[]'::jsonb) into ps from players p where p.room_id=r.id;
 return jsonb_build_object('room',to_jsonb(r),'players',ps);
end $$;
grant execute on function public.get_room_snapshot(text) to authenticated;
