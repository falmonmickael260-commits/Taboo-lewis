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
(1,'MICKEY',array['noir','oreilles','Minnie','gants','rouge'],'Films'),
(2,'MINNIE',array['nœud','Mickey','pois','robe','rose'],'Films'),
(3,'DONALD',array['canard','marin','bleu','bec','colère'],'Films'),
(4,'DAISY',array['canard','Donald','violet','nœud','amie'],'Films'),
(5,'DINGO',array['chien','maladroit','chapeau','vert','grand'],'Films'),
(6,'PLUTO',array['chien','jaune','collier','os','aboyer'],'Films'),
(7,'PICSOU',array['argent','coffre','riche','pièces','canard'],'Films'),
(8,'SIMBA',array['petit','roi','savane','père','bébé'],'Films'),
(9,'NALA',array['lionne','Simba','amie','reine','chasse'],'Films'),
(10,'MUFASA',array['père','lion','roi','ciel','savane'],'Films'),
(11,'SCAR',array['méchant','oncle','cicatrice','lion','trône'],'Films'),
(12,'TIMON',array['Pumbaa','insectes','petit','Hakuna','désert'],'Films'),
(13,'PUMBAA',array['Timon','cochon','gaz','savane','insectes'],'Films'),
(14,'BAMBI',array['faon','forêt','mère','cerf','Panpan'],'Films'),
(15,'PANPAN',array['lapin','pied','Bambi','gris','forêt'],'Films'),
(16,'DUMBO',array['gris','oreilles','voler','cirque','bébé'],'Films'),
(17,'PINOCCHIO',array['nez','bois','vérité','garçon','pantin'],'Films'),
(18,'CENDRILLON',array['robe','bal','minuit','citrouille','prince'],'Films'),
(19,'ARIEL',array['sirène','mer','cheveux','poisson','prince'],'Films'),
(20,'BELLE',array['bête','rose','livres','château','jaune'],'Films'),
(21,'JASMINE',array['princesse','tapis','tigre','palais','bleu'],'Films'),
(22,'ALADDIN',array['lampe','tapis','Jasmine','voleur','singe'],'Films'),
(23,'GÉNIE',array['lampe','vœux','bleu','magie','libérer'],'Films'),
(24,'MULAN',array['Chine','guerrière','dragon','père','armée'],'Films'),
(25,'POCAHONTAS',array['nature','vent','rivière','couleurs','forêt'],'Films'),
(26,'RAIPONCE',array['cheveux','tour','blonde','tresse','fleurs'],'Films'),
(27,'AURORE',array['princesse','dormir','forêt','rose','baiser'],'Films'),
(28,'MALÉFIQUE',array['cornes','fée','dragon','méchante','sort'],'Films'),
(29,'ELSA',array['reine','glace','blonde','pouvoirs','sœur'],'Films'),
(30,'ANNA',array['Elsa','sœur','rousse','princesse','tresses'],'Films'),
(31,'OLAF',array['blanc','carotte','été','bonhomme','câlin'],'Films'),
(32,'SVEN',array['renne','traîneau','carotte','glace','bois'],'Films'),
(33,'VAIANA',array['océan','île','bateau','poulet','cœur'],'Films'),
(34,'STITCH',array['petit','extraterrestre','oreilles','famille','Hawaï'],'Films'),
(35,'LILO',array['Stitch','fille','Hawaï','danse','sœur'],'Films'),
(36,'WINNIE',array['ours','miel','rouge','pot','forêt'],'Films'),
(37,'TIGROU',array['tigre','bondir','queue','rayures','orange'],'Films'),
(38,'PORCINET',array['cochon','rose','peur','ami','petit'],'Films'),
(39,'BOURRIQUET',array['âne','triste','queue','gris','cabane'],'Films'),
(40,'BALOO',array['ours','jungle','miel','danser','rivière'],'Films'),
(41,'MOWGLI',array['enfant','jungle','loup','ours','garçon'],'Films'),
(42,'TARZAN',array['liane','singe','jungle','crier','gorille'],'Films'),
(43,'ALICE',array['lapin','pays','merveilles','thé','robe'],'Films'),
(44,'CLOCHETTE',array['fée','ailes','verte','poudre','voler'],'Films'),
(45,'CRUELLA',array['chiens','fourrure','noir','blanc','méchante'],'Films'),
(46,'NEMO',array['blanc','orange','papa','océan','perdu'],'Films'),
(47,'DORY',array['mémoire','poisson','oublier','bleu','mer'],'Films'),
(48,'WOODY',array['jouet','cowboy','chapeau','shérif','bottes'],'Films'),
(49,'BUZZ',array['espace','jouet','éclair','voler','infini'],'Films'),
(50,'RATATOUILLE',array['souris','cuisine','Paris','chef','légumes'],'Films'),
(51,'CARS',array['voiture','course','rouge','Pixar','vitesse'],'Films'),
(52,'COCO',array['musique','squelette','guitare','famille','Mexique'],'Films'),
(53,'ENCANTO',array['famille','maison','magie','Colombie','Bruno'],'Films'),
(54,'REBELLE',array['rousse','arc','ours','princesse','cheveux'],'Films'),
(55,'DISNEY',array['château','dessins','animés','parc','souris'],'Films'),
(56,'PIXAR',array['lampe','films','animation','jouets','studio'],'Films'),
(57,'PRINCESSE',array['couronne','robe','bal','château','reine'],'Films'),
(58,'PIRATE',array['trésor','bateau','crochet','œil','mer'],'Films'),
(59,'SIRÈNE',array['poisson','queue','mer','chanter','fille'],'Films'),
(60,'DRAGON',array['feu','ailes','voler','monstre','écailles'],'Films'),
(61,'FÉE',array['baguette','magie','ailes','petite','poudre'],'Films'),
(62,'SORCIÈRE',array['balai','chapeau','potion','nez','chat'],'Films'),
(63,'FANTÔME',array['blanc','peur','drap','maison','esprit'],'Films'),
(64,'VAMPIRE',array['dents','sang','nuit','cape','ail'],'Films'),
(65,'MONSTRE',array['peur','lit','vert','griffes','géant'],'Films'),
(66,'ROBOT',array['métal','machine','boutons','futur','piles'],'Films'),
(67,'LICORNE',array['cheval','blanc','rose','magie','couleurs'],'Films'),
(68,'DINOSAURE',array['géant','disparu','dents','fossile','vert'],'Films'),
(69,'SUPERMAN',array['voler','cape','rouge','héros','force'],'Films'),
(70,'BATMAN',array['nuit','chauve-souris','noir','masque','héros'],'Films'),
(71,'CHIEN',array['animal','os','laisse','fidèle','niche'],'Animaux'),
(72,'CHAT',array['animal','moustaches','lait','souris','griffes'],'Animaux'),
(73,'LAPIN',array['carotte','oreilles','sauter','blanc','terrier'],'Animaux'),
(74,'HAMSTER',array['roue','cage','graines','petit','joues'],'Animaux'),
(75,'SOURIS',array['fromage','grise','piège','petite','trou'],'Animaux'),
(76,'RAT',array['égouts','queue','gris','gros','cave'],'Animaux'),
(77,'CHEVAL',array['galop','selle','crinière','monter','ferme'],'Animaux'),
(78,'PONEY',array['petit','cheval','enfant','selle','crinière'],'Animaux'),
(79,'ÂNE',array['oreilles','gris','ferme','têtu','dos'],'Animaux'),
(80,'VACHE',array['animal','ferme','taches','herbe','cornes'],'Animaux'),
(81,'VEAU',array['vache','petit','lait','ferme','viande'],'Animaux'),
(82,'TAUREAU',array['cornes','rouge','fort','vache','courir'],'Animaux'),
(83,'MOUTON',array['laine','blanc','troupeau','ferme','berger'],'Animaux'),
(84,'AGNEAU',array['mouton','petit','blanc','ferme','laine'],'Animaux'),
(85,'CHÈVRE',array['fromage','cornes','lait','montagne','barbe'],'Animaux'),
(86,'COCHON',array['rose','boue','ferme','jambon','queue'],'Animaux'),
(87,'POULE',array['œuf','ferme','plumes','graines','picorer'],'Animaux'),
(88,'COQ',array['matin','chanter','ferme','rouge','crête'],'Animaux'),
(89,'POUSSIN',array['jaune','œuf','bébé','plumes','ferme'],'Animaux'),
(90,'CANARD',array['mare','bec','jaune','plumes','nager'],'Animaux'),
(91,'OIE',array['blanche','cou','ferme','plumes','bec'],'Animaux'),
(92,'DINDE',array['Noël','ferme','four','plumes','repas'],'Animaux'),
(93,'OISEAU',array['ailes','nid','ciel','plumes','bec'],'Animaux'),
(94,'PIGEON',array['ville','gris','pain','place','voler'],'Animaux'),
(95,'PERROQUET',array['parler','couleurs','répéter','pirate','bec'],'Animaux'),
(96,'AIGLE',array['ciel','ailes','montagne','bec','rapace'],'Animaux'),
(97,'HIBOU',array['nuit','yeux','arbre','plumes','forêt'],'Animaux'),
(98,'CHOUETTE',array['nuit','voler','yeux','oiseau','forêt'],'Animaux'),
(99,'CYGNE',array['blanc','lac','cou','beau','plumes'],'Animaux'),
(100,'MOUETTE',array['mer','blanche','plage','voler','poisson'],'Animaux'),
(101,'FLAMANT',array['rose','patte','oiseau','cou','eau'],'Animaux'),
(102,'AUTRUCHE',array['courir','sable','tête','plumes','grand'],'Animaux'),
(103,'PINGOUIN',array['noir','blanc','froid','glace','oiseau'],'Animaux'),
(104,'LION',array['roi','crinière','savane','rugir','fauve'],'Animaux'),
(105,'TIGRE',array['rayures','orange','noir','félin','jungle'],'Animaux'),
(106,'LÉOPARD',array['taches','félin','arbre','rapide','jaune'],'Animaux'),
(107,'GUÉPARD',array['rapide','courir','taches','savane','vitesse'],'Animaux'),
(108,'ÉLÉPHANT',array['animal','gris','grand','oreilles','Afrique'],'Animaux'),
(109,'GIRAFE',array['Afrique','taches','jaune','feuilles','grande'],'Animaux'),
(110,'ZÈBRE',array['rayures','noir','blanc','cheval','savane'],'Animaux'),
(111,'SINGE',array['banane','arbre','grimper','jungle','queue'],'Animaux'),
(112,'GORILLE',array['singe','fort','noir','forêt','bras'],'Animaux'),
(113,'PANDA',array['bambou','Chine','noir','blanc','ours'],'Animaux'),
(114,'KOALA',array['Australie','arbre','gris','dormir','feuilles'],'Animaux'),
(115,'KANGOUROU',array['poche','Australie','sauter','bébé','queue'],'Animaux'),
(116,'OURS',array['miel','brun','forêt','peluche','hiver'],'Animaux'),
(117,'LOUP',array['hurler','lune','forêt','meute','dents'],'Animaux'),
(118,'RENARD',array['roux','rusé','queue','forêt','poules'],'Animaux'),
(119,'CERF',array['bois','forêt','cornes','grand','chasse'],'Animaux'),
(120,'ÉCUREUIL',array['noisette','arbre','queue','roux','grimper'],'Animaux'),
(121,'HÉRISSON',array['piques','boule','jardin','petit','dos'],'Animaux'),
(122,'TORTUE',array['lente','carapace','mer','verte','marcher'],'Animaux'),
(123,'CROCODILE',array['dents','vert','rivière','bouche','long'],'Animaux'),
(124,'SERPENT',array['ramper','langue','venin','long','peur'],'Animaux'),
(125,'LÉZARD',array['soleil','queue','mur','vert','pierre'],'Animaux'),
(126,'GRENOUILLE',array['verte','sauter','mare','prince','mouche'],'Animaux'),
(127,'ESCARGOT',array['coquille','lent','pluie','bave','jardin'],'Animaux'),
(128,'ARAIGNÉE',array['huit','pattes','peur','noir','mur'],'Animaux'),
(129,'ABEILLE',array['insecte','ruche','fleurs','jaune','piquer'],'Animaux'),
(130,'GUÊPE',array['piquer','jaune','noir','été','insecte'],'Animaux'),
(131,'MOUCHE',array['voler','noir','insecte','ailes','bruit'],'Animaux'),
(132,'MOUSTIQUE',array['piquer','sang','été','nuit','bouton'],'Animaux'),
(133,'FOURMI',array['petite','travail','sucre','colonie','noire'],'Animaux'),
(134,'PAPILLON',array['ailes','couleurs','fleurs','chenille','voler'],'Animaux'),
(135,'COCCINELLE',array['points','rouge','noir','chance','jardin'],'Animaux'),
(136,'CHENILLE',array['papillon','feuilles','ramper','verte','poils'],'Animaux'),
(137,'POISSON',array['eau','nager','rouge','aquarium','nageoires'],'Animaux'),
(138,'REQUIN',array['dents','mer','peur','aileron','plage'],'Animaux'),
(139,'DAUPHIN',array['sauter','mer','gris','intelligent','nager'],'Animaux'),
(140,'BALEINE',array['grande','mer','jet','bleu','géante'],'Animaux'),
(141,'PIEUVRE',array['bras','mer','encre','huit','tentacules'],'Animaux'),
(142,'CRABE',array['pinces','plage','rouge','sable','marcher'],'Animaux'),
(143,'CREVETTE',array['rose','petite','mer','queue','manger'],'Animaux'),
(144,'MÉDUSE',array['piquer','mer','transparente','plage','eau'],'Animaux'),
(145,'PHOQUE',array['glace','mer','gris','moustaches','poisson'],'Animaux'),
(146,'CHAMEAU',array['bosses','désert','sable','chaud','dos'],'Animaux'),
(147,'RHINOCÉROS',array['corne','gris','lourd','savane','nez'],'Animaux'),
(148,'HIPPOPOTAME',array['gros','eau','bouche','Afrique','gris'],'Animaux'),
(149,'PAON',array['plumes','roue','bleu','oiseau','couleurs'],'Animaux'),
(150,'TAUPE',array['terre','trou','jardin','aveugle','creuser'],'Animaux'),
(151,'POMME',array['rouge','fruit','arbre','croquer','verte'],'Nourriture'),
(152,'BANANE',array['longue','fruit','singe','peau','courbe'],'Nourriture'),
(153,'POIRE',array['fruit','verte','jus','arbre','sucrée'],'Nourriture'),
(154,'FRAISE',array['rouge','fruit','sucre','crème','printemps'],'Nourriture'),
(155,'FRAMBOISE',array['rose','fruit','petite','confiture','rouge'],'Nourriture'),
(156,'CERISE',array['rouge','noyau','queue','fruit','gâteau'],'Nourriture'),
(157,'ORANGE',array['jus','fruit','couleur','presser','rond'],'Nourriture'),
(158,'CITRON',array['jaune','acide','jus','presser','fruit'],'Nourriture'),
(159,'RAISIN',array['grappe','vin','violet','fruit','grains'],'Nourriture'),
(160,'PÊCHE',array['fruit','noyau','peau','douce','été'],'Nourriture'),
(161,'ABRICOT',array['orange','noyau','été','fruit','confiture'],'Nourriture'),
(162,'KIWI',array['vert','poils','fruit','graines','marron'],'Nourriture'),
(163,'ANANAS',array['jaune','île','fruit','jus','feuilles'],'Nourriture'),
(164,'MANGUE',array['fruit','orange','exotique','jus','noyau'],'Nourriture'),
(165,'MELON',array['été','orange','rond','jambon','pépins'],'Nourriture'),
(166,'PASTÈQUE',array['eau','été','rouge','verte','pépins'],'Nourriture'),
(167,'NOISETTE',array['écureuil','chocolat','coque','arbre','petite'],'Nourriture'),
(168,'NOIX',array['coque','casser','arbre','huile','dure'],'Nourriture'),
(169,'TOMATE',array['rouge','salade','sauce','ronde','jardin'],'Nourriture'),
(170,'CAROTTE',array['orange','lapin','légume','râper','longue'],'Nourriture'),
(171,'CONCOMBRE',array['vert','salade','long','rondelles','eau'],'Nourriture'),
(172,'SALADE',array['verte','feuilles','vinaigrette','bol','laitue'],'Nourriture'),
(173,'PATATE',array['terre','frites','purée','légume','four'],'Nourriture'),
(174,'COURGETTE',array['verte','légume','longue','soupe','rondelle'],'Nourriture'),
(175,'CITROUILLE',array['orange','Halloween','soupe','ronde','creuser'],'Nourriture'),
(176,'CHAMPIGNON',array['forêt','chapeau','pied','pizza','cueillir'],'Nourriture'),
(177,'OIGNON',array['pleurer','couper','soupe','cuisine','blanc'],'Nourriture'),
(178,'MAÏS',array['jaune','grains','épi','salade','popcorn'],'Nourriture'),
(179,'AVOCAT',array['vert','noyau','salade','peau','fruit'],'Nourriture'),
(180,'OLIVE',array['huile','verte','noire','apéro','pizza'],'Nourriture'),
(181,'CORNICHON',array['vert','petit','vinaigre','bocal','croquant'],'Nourriture'),
(182,'HARICOT',array['vert','légume','long','rouge','boîte'],'Nourriture'),
(183,'BROCOLI',array['vert','arbre','légume','vapeur','chou'],'Nourriture'),
(184,'PAIN',array['boulangerie','tranche','croûte','farine','mie'],'Nourriture'),
(185,'BAGUETTE',array['pain','longue','boulangerie','France','croûte'],'Nourriture'),
(186,'CROISSANT',array['matin','beurre','boulangerie','lune','café'],'Nourriture'),
(187,'BRIOCHE',array['moelleuse','beurre','sucre','matin','tranche'],'Nourriture'),
(188,'TARTINE',array['pain','beurre','confiture','matin','griller'],'Nourriture'),
(189,'CÉRÉALES',array['lait','bol','matin','chocolat','grains'],'Nourriture'),
(190,'BISCOTTE',array['pain','sèche','matin','beurre','craquer'],'Nourriture'),
(191,'BEURRE',array['jaune','pain','lait','tartiner','fondre'],'Nourriture'),
(192,'CONFITURE',array['fruits','pot','sucre','pain','fraise'],'Nourriture'),
(193,'MIEL',array['abeille','pot','sucre','jaune','fleurs'],'Nourriture'),
(194,'LAIT',array['blanc','vache','boire','chocolat','bol'],'Nourriture'),
(195,'FROMAGE',array['lait','souris','trou','fondue','odeur'],'Nourriture'),
(196,'YAOURT',array['lait','pot','cuillère','dessert','fruits'],'Nourriture'),
(197,'ŒUF',array['poule','jaune','blanc','coquille','casser'],'Nourriture'),
(198,'OMELETTE',array['œufs','poêle','battre','fromage','plat'],'Nourriture'),
(199,'JAMBON',array['rose','cochon','tranche','sandwich','viande'],'Nourriture'),
(200,'SAUCISSE',array['barbecue','viande','longue','pain','griller'],'Nourriture'),
(201,'POULET',array['viande','rôti','ferme','cuisse','four'],'Nourriture'),
(202,'STEAK',array['viande','bœuf','haché','frites','cuisson'],'Nourriture'),
(203,'SAUMON',array['poisson','rose','fumé','mer','tranche'],'Nourriture'),
(204,'THON',array['poisson','boîte','salade','mer','huile'],'Nourriture'),
(205,'RIZ',array['blanc','grains','Chine','bol','cuire'],'Nourriture'),
(206,'PÂTES',array['Italie','sauce','eau','fromage','cuire'],'Nourriture'),
(207,'SPAGHETTI',array['longs','Italie','tomate','fourchette','sauce'],'Nourriture'),
(208,'LASAGNES',array['couches','Italie','viande','four','fromage'],'Nourriture'),
(209,'PIZZA',array['ronde','pâte','tomate','fromage','four'],'Nourriture'),
(210,'BURGER',array['pain','viande','fromage','frites','rond'],'Nourriture'),
(211,'FRITES',array['huile','patate','sel','longues','jaunes'],'Nourriture'),
(212,'SANDWICH',array['pain','jambon','pique-nique','manger','fromage'],'Nourriture'),
(213,'KEBAB',array['viande','pain','sauce','frites','broche'],'Nourriture'),
(214,'TACOS',array['galette','sauce','viande','frites','fromage'],'Nourriture'),
(215,'SOUPE',array['légumes','chaude','bol','cuillère','hiver'],'Nourriture'),
(216,'PURÉE',array['patate','écraser','lait','bébé','beurre'],'Nourriture'),
(217,'RACLETTE',array['fromage','hiver','fondre','patates','jambon'],'Nourriture'),
(218,'CRÊPE',array['ronde','poêle','sucre','Bretagne','fine'],'Nourriture'),
(219,'GAUFRE',array['carrés','sucre','chaude','pâte','chocolat'],'Nourriture'),
(220,'GÂTEAU',array['anniversaire','bougies','dessert','four','parts'],'Nourriture'),
(221,'TARTE',array['pommes','pâte','ronde','dessert','fruits'],'Nourriture'),
(222,'BISCUIT',array['sec','goûter','chocolat','paquet','croquer'],'Nourriture'),
(223,'COOKIE',array['pépites','chocolat','rond','américain','goûter'],'Nourriture'),
(224,'DONUT',array['trou','rond','sucre','rose','américain'],'Nourriture'),
(225,'BEIGNET',array['sucre','huile','rond','carnaval','pâte'],'Nourriture'),
(226,'CHOCOLAT',array['tablette','noir','lait','cacao','fondre'],'Nourriture'),
(227,'BONBON',array['sucre','enfant','sachet','couleurs','dents'],'Nourriture'),
(228,'SUCETTE',array['bonbon','bâton','lécher','sucre','bouche'],'Nourriture'),
(229,'GLACE',array['froid','cornet','été','vanille','boule'],'Nourriture'),
(230,'VANILLE',array['parfum','jaune','dessert','gousse','glace'],'Nourriture'),
(231,'CARAMEL',array['sucre','marron','beurre','chaud','bonbon'],'Nourriture'),
(232,'POPCORN',array['cinéma','maïs','sucre','sel','film'],'Nourriture'),
(233,'CHIPS',array['paquet','sel','apéro','croquer','fines'],'Nourriture'),
(234,'SUCRE',array['blanc','café','poudre','doux','morceau'],'Nourriture'),
(235,'SEL',array['blanc','poivre','mer','cuisine','grains'],'Nourriture'),
(236,'POIVRE',array['noir','sel','piquer','moulin','cuisine'],'Nourriture'),
(237,'FARINE',array['blanche','poudre','gâteau','blé','pain'],'Nourriture'),
(238,'HUILE',array['bouteille','olive','frire','cuisine','liquide'],'Nourriture'),
(239,'KETCHUP',array['rouge','tomate','frites','sauce','bouteille'],'Nourriture'),
(240,'MAYONNAISE',array['sauce','œuf','huile','frites','blanche'],'Nourriture'),
(241,'MOUTARDE',array['jaune','pique','sauce','pot','Dijon'],'Nourriture'),
(242,'EAU',array['boire','verre','bouteille','robinet','soif'],'Nourriture'),
(243,'JUS',array['fruit','orange','verre','boire','presser'],'Nourriture'),
(244,'LIMONADE',array['citron','bulles','sucre','boire','verre'],'Nourriture'),
(245,'SODA',array['bulles','sucre','canette','boire','cola'],'Nourriture'),
(246,'SIROP',array['eau','sucre','grenadine','verre','bouteille'],'Nourriture'),
(247,'CAFÉ',array['noir','tasse','matin','boire','chaud'],'Nourriture'),
(248,'THÉ',array['tasse','chaud','sachet','citron','boire'],'Nourriture'),
(249,'MENTHE',array['verte','fraîche','feuilles','sirop','goût'],'Nourriture'),
(250,'COMPOTE',array['pomme','fruit','dessert','cuillère','bébé'],'Nourriture'),
(251,'TABLE',array['manger','pieds','bois','poser','cuisine'],'Objets'),
(252,'CHAISE',array['asseoir','dossier','pieds','table','bois'],'Objets'),
(253,'CANAPÉ',array['salon','asseoir','télé','coussins','repos'],'Objets'),
(254,'FAUTEUIL',array['assis','salon','bras','confortable','place'],'Objets'),
(255,'LIT',array['dormir','nuit','matelas','chambre','drap'],'Objets'),
(256,'OREILLER',array['tête','dormir','lit','doux','nuit'],'Objets'),
(257,'COUETTE',array['lit','hiver','chaud','dormir','couverture'],'Objets'),
(258,'DRAP',array['lit','blanc','tissu','dormir','matelas'],'Objets'),
(259,'MATELAS',array['dormir','lit','mou','ressorts','épais'],'Objets'),
(260,'COUSSIN',array['canapé','doux','tête','salon','carré'],'Objets'),
(261,'ARMOIRE',array['vêtements','portes','chambre','ranger','bois'],'Objets'),
(262,'TIROIR',array['ouvrir','meuble','ranger','poignée','tirer'],'Objets'),
(263,'ÉTAGÈRE',array['livres','mur','poser','bois','ranger'],'Objets'),
(264,'BUREAU',array['travail','ordinateur','chaise','table','écrire'],'Objets'),
(265,'LAMPE',array['lumière','allumer','nuit','ampoule','chevet'],'Objets'),
(266,'AMPOULE',array['lumière','verre','plafond','électrique','visser'],'Objets'),
(267,'BOUGIE',array['flamme','cire','anniversaire','souffler','lumière'],'Objets'),
(268,'MIROIR',array['reflet','visage','regarder','salle','verre'],'Objets'),
(269,'TAPIS',array['sol','salon','doux','pieds','poser'],'Objets'),
(270,'RIDEAU',array['fenêtre','tissu','cacher','soleil','fermer'],'Objets'),
(271,'PORTE',array['ouvrir','clé','poignée','entrée','fermer'],'Objets'),
(272,'FENÊTRE',array['vitre','ouvrir','air','maison','dehors'],'Objets'),
(273,'CLÉ',array['maison','ouvrir','porte','métal','voiture'],'Objets'),
(274,'CADENAS',array['clé','fermer','code','vélo','métal'],'Objets'),
(275,'SONNETTE',array['porte','bruit','entrée','appuyer','visite'],'Objets'),
(276,'ESCALIER',array['marches','monter','descendre','étage','maison'],'Objets'),
(277,'HORLOGE',array['heure','aiguilles','mur','temps','ronde'],'Objets'),
(278,'RÉVEIL',array['matin','sonner','dormir','heure','lit'],'Objets'),
(279,'MONTRE',array['poignet','heure','bracelet','temps','aiguilles'],'Objets'),
(280,'LUNETTES',array['yeux','voir','soleil','nez','verres'],'Objets'),
(281,'PARAPLUIE',array['abri','ouvrir','protéger','manche','gouttes'],'Objets'),
(282,'SAC',array['porter','dos','affaires','école','main'],'Objets'),
(283,'VALISE',array['voyage','vêtements','roulettes','partir','vacances'],'Objets'),
(284,'PORTEFEUILLE',array['argent','poche','billets','cartes','cuir'],'Objets'),
(285,'PIÈCE',array['argent','ronde','monnaie','métal','euro'],'Objets'),
(286,'BILLET',array['argent','papier','euro','payer','banque'],'Objets'),
(287,'CARTE',array['jouer','banque','payer','poche','puce'],'Objets'),
(288,'LIVRE',array['lire','pages','histoire','couverture','papier'],'Objets'),
(289,'CAHIER',array['école','pages','écrire','lignes','devoirs'],'Objets'),
(290,'STYLO',array['écrire','encre','bleu','trousse','papier'],'Objets'),
(291,'CRAYON',array['mine','écrire','bois','dessiner','tailler'],'Objets'),
(292,'GOMME',array['effacer','crayon','trousse','erreur','école'],'Objets'),
(293,'RÈGLE',array['mesurer','droite','trousse','tracer','centimètres'],'Objets'),
(294,'CISEAUX',array['couper','papier','lames','doigts','école'],'Objets'),
(295,'COLLE',array['papier','tube','bâton','fixer','école'],'Objets'),
(296,'FEUTRE',array['couleur','dessiner','bouchon','trousse','papier'],'Objets'),
(297,'PINCEAU',array['peinture','poils','dessiner','couleur','tableau'],'Objets'),
(298,'TABLEAU',array['mur','craie','écrire','classe','maître'],'Objets'),
(299,'CARTABLE',array['école','dos','cahiers','porter','enfant'],'Objets'),
(300,'TROUSSE',array['crayons','école','stylos','gomme','ranger'],'Objets'),
(301,'PAPIER',array['feuille','blanc','écrire','arbre','plier'],'Objets'),
(302,'ENVELOPPE',array['lettre','timbre','poster','papier','adresse'],'Objets'),
(303,'TIMBRE',array['lettre','poste','coller','enveloppe','coin'],'Objets'),
(304,'JOURNAL',array['lire','nouvelles','papier','matin','pages'],'Objets'),
(305,'PHOTO',array['image','souvenir','appareil','sourire','cadre'],'Objets'),
(306,'CADRE',array['photo','mur','bois','accrocher','image'],'Objets'),
(307,'CADEAU',array['anniversaire','Noël','offrir','papier','surprise'],'Objets'),
(308,'BOÎTE',array['carton','ranger','couvercle','ouvrir','carré'],'Objets'),
(309,'BOUTEILLE',array['boire','eau','bouchon','verre','plastique'],'Objets'),
(310,'VERRE',array['boire','eau','fragile','transparent','table'],'Objets'),
(311,'TASSE',array['café','thé','anse','boire','chaud'],'Objets'),
(312,'BOL',array['lait','céréales','soupe','matin','rond'],'Objets'),
(313,'ASSIETTE',array['manger','ronde','table','plat','repas'],'Objets'),
(314,'FOURCHETTE',array['dents','manger','couteau','main','piquer'],'Objets'),
(315,'CUILLÈRE',array['soupe','manger','petite','dessert','métal'],'Objets'),
(316,'COUTEAU',array['couper','lame','fourchette','table','viande'],'Objets'),
(317,'POÊLE',array['cuire','crêpe','manche','feu','cuisine'],'Objets'),
(318,'CASSEROLE',array['eau','pâtes','cuisine','manche','bouillir'],'Objets'),
(319,'MARMITE',array['soupe','cuisine','grande','couvercle','cuire'],'Objets'),
(320,'FOUR',array['cuire','chaud','cuisine','gâteau','pizza'],'Objets'),
(321,'FRIGO',array['froid','cuisine','aliments','porte','lait'],'Objets'),
(322,'ÉPONGE',array['vaisselle','laver','eau','jaune','mousse'],'Objets'),
(323,'ROBINET',array['eau','couler','ouvrir','mains','évier'],'Objets'),
(324,'ÉVIER',array['cuisine','eau','laver','vaisselle','robinet'],'Objets'),
(325,'POUBELLE',array['jeter','déchets','sac','sale','vider'],'Objets'),
(326,'BALAI',array['sol','poussière','nettoyer','manche','sorcière'],'Objets'),
(327,'ASPIRATEUR',array['poussière','bruit','sol','ménage','tapis'],'Objets'),
(328,'SAVON',array['laver','mousse','mains','propre','douche'],'Objets'),
(329,'SHAMPOING',array['cheveux','laver','mousse','douche','bouteille'],'Objets'),
(330,'BROSSE',array['cheveux','dents','poils','coiffer','manche'],'Objets'),
(331,'PEIGNE',array['cheveux','dents','coiffer','nœuds','plastique'],'Objets'),
(332,'DENTIFRICE',array['tube','brosse','menthe','bouche','blanc'],'Objets'),
(333,'SERVIETTE',array['sécher','bain','plage','tissu','mains'],'Objets'),
(334,'BAIGNOIRE',array['eau','mousse','laver','salle','douche'],'Objets'),
(335,'DOUCHE',array['eau','laver','savon','matin','chaude'],'Objets'),
(336,'PARFUM',array['odeur','sentir','bouteille','fleurs','cou'],'Objets'),
(337,'RASOIR',array['barbe','couper','poils','mousse','visage'],'Objets'),
(338,'PANSEMENT',array['blessure','coller','sang','doigt','bobo'],'Objets'),
(339,'THERMOMÈTRE',array['fièvre','température','degrés','malade','mesurer'],'Objets'),
(340,'MARTEAU',array['clou','taper','outil','bois','manche'],'Objets'),
(341,'CLOU',array['marteau','mur','planter','métal','pointe'],'Objets'),
(342,'TOURNEVIS',array['outil','serrer','meuble','manche','métal'],'Objets'),
(343,'ÉCHELLE',array['monter','barreaux','mur','haut','toit'],'Objets'),
(344,'CORDE',array['sauter','nœud','tirer','attacher','longue'],'Objets'),
(345,'FICELLE',array['nœud','attacher','fine','paquet','tirer'],'Objets'),
(346,'AIGUILLE',array['coudre','fil','piquer','pointe','tissu'],'Objets'),
(347,'BOUTON',array['chemise','trou','fermer','rond','coudre'],'Objets'),
(348,'PULL',array['laine','hiver','chaud','manches','vêtement'],'Objets'),
(349,'PANTALON',array['jambes','jean','ceinture','long','porter'],'Objets'),
(350,'SHORT',array['été','jambes','court','sport','vacances'],'Objets'),
(351,'ROBE',array['fille','jupe','longue','soirée','vêtement'],'Objets'),
(352,'JUPE',array['robe','jambes','courte','fille','porter'],'Objets'),
(353,'CHEMISE',array['boutons','col','manches','travail','homme'],'Objets'),
(354,'MANTEAU',array['hiver','froid','chaud','veste','dehors'],'Objets'),
(355,'VESTE',array['manches','manteau','fermer','porter','froid'],'Objets'),
(356,'PYJAMA',array['nuit','dormir','lit','vêtement','soir'],'Objets'),
(357,'SLIP',array['dessous','garçon','culotte','vêtement','élastique'],'Objets'),
(358,'CHAUSSETTE',array['pied','chaussure','paire','trou','laine'],'Objets'),
(359,'CHAUSSURE',array['pied','lacets','paire','marcher','semelle'],'Objets'),
(360,'BOTTE',array['pluie','pied','caoutchouc','hiver','haute'],'Objets'),
(361,'SANDALE',array['été','pied','plage','ouverte','chaussure'],'Objets'),
(362,'BONNET',array['tête','hiver','laine','froid','oreilles'],'Objets'),
(363,'CHAPEAU',array['tête','soleil','porter','rond','bord'],'Objets'),
(364,'CASQUETTE',array['tête','visière','soleil','sport','porter'],'Objets'),
(365,'ÉCHARPE',array['cou','hiver','laine','chaud','froid'],'Objets'),
(366,'GANT',array['main','doigts','hiver','froid','paire'],'Objets'),
(367,'CEINTURE',array['taille','pantalon','boucle','cuir','serrer'],'Objets'),
(368,'BAGUE',array['doigt','mariage','bijou','or','diamant'],'Objets'),
(369,'COLLIER',array['cou','bijou','perles','chaîne','porter'],'Objets'),
(370,'BRACELET',array['poignet','bijou','montre','perles','porter'],'Objets'),
(371,'MAISON',array['toit','famille','habiter','porte','jardin'],'Lieux'),
(372,'APPARTEMENT',array['immeuble','étage','habiter','balcon','pièces'],'Lieux'),
(373,'CHAMBRE',array['dormir','lit','pièce','nuit','maison'],'Lieux'),
(374,'CUISINE',array['repas','four','manger','préparer','pièce'],'Lieux'),
(375,'SALON',array['canapé','télé','pièce','famille','maison'],'Lieux'),
(376,'GARAGE',array['voiture','ranger','porte','maison','parking'],'Lieux'),
(377,'JARDIN',array['fleurs','herbe','maison','dehors','plantes'],'Lieux'),
(378,'BALCON',array['appartement','dehors','étage','vue','terrasse'],'Lieux'),
(379,'ÉCOLE',array['classe','enfants','apprendre','maîtresse','devoirs'],'Lieux'),
(380,'COLLÈGE',array['école','élèves','cours','professeurs','sixième'],'Lieux'),
(381,'CANTINE',array['midi','manger','école','plateau','repas'],'Lieux'),
(382,'BIBLIOTHÈQUE',array['livres','lire','silence','emprunter','rayons'],'Lieux'),
(383,'HÔPITAL',array['médecin','malade','soigner','urgence','lit'],'Lieux'),
(384,'PHARMACIE',array['médicaments','croix','verte','malade','acheter'],'Lieux'),
(385,'BOULANGERIE',array['pain','croissant','baguette','acheter','matin'],'Lieux'),
(386,'RESTAURANT',array['manger','serveur','menu','table','repas'],'Lieux'),
(387,'SUPERMARCHÉ',array['courses','chariot','caisse','acheter','rayons'],'Lieux'),
(388,'MARCHÉ',array['fruits','légumes','place','acheter','matin'],'Lieux'),
(389,'MAGASIN',array['acheter','vendre','caisse','vitrine','boutique'],'Lieux'),
(390,'BANQUE',array['argent','compte','retirer','carte','payer'],'Lieux'),
(391,'POSTE',array['courrier','lettre','colis','timbre','envoyer'],'Lieux'),
(392,'CINÉMA',array['film','écran','popcorn','salle','regarder'],'Lieux'),
(393,'THÉÂTRE',array['scène','acteurs','spectacle','rideau','public'],'Lieux'),
(394,'MUSÉE',array['tableaux','art','visite','peinture','histoire'],'Lieux'),
(395,'CIRQUE',array['clown','chapiteau','spectacle','piste','acrobate'],'Lieux'),
(396,'ZOO',array['animaux','cages','lion','visite','singe'],'Lieux'),
(397,'PARC',array['arbres','jeux','promenade','enfants','banc'],'Lieux'),
(398,'PISCINE',array['eau','nager','maillot','plonger','été'],'Lieux'),
(399,'STADE',array['foot','match','ballon','public','équipe'],'Lieux'),
(400,'PLAGE',array['sable','mer','soleil','vacances','serviette'],'Lieux'),
(401,'FORÊT',array['arbres','bois','promenade','animaux','feuilles'],'Lieux'),
(402,'MONTAGNE',array['neige','sommet','ski','grimper','haute'],'Lieux'),
(403,'CAMPAGNE',array['ferme','champs','village','nature','calme'],'Lieux'),
(404,'FERME',array['animaux','vache','tracteur','champs','poules'],'Lieux'),
(405,'CHÂTEAU',array['roi','princesse','tours','chevalier','pierre'],'Lieux'),
(406,'PRISON',array['barreaux','enfermé','police','sortir','cellule'],'Lieux'),
(407,'GARE',array['train','quai','billet','départ','rails'],'Lieux'),
(408,'AÉROPORT',array['avion','voyage','valise','décoller','départ'],'Lieux'),
(409,'HÔTEL',array['dormir','chambre','vacances','nuit','réception'],'Lieux'),
(410,'CAMPING',array['tente','vacances','dormir','caravane','dehors'],'Lieux'),
(411,'ÎLE',array['mer','bateau','plage','sable','eau'],'Lieux'),
(412,'DÉSERT',array['sable','chaud','chameau','soleil','sec'],'Lieux'),
(413,'VILLE',array['rues','immeubles','voitures','habitants','centre'],'Lieux'),
(414,'VILLAGE',array['petit','maisons','campagne','habitants','église'],'Lieux'),
(415,'RUE',array['voitures','trottoir','maisons','marcher','route'],'Lieux'),
(416,'PONT',array['traverser','rivière','route','eau','passer'],'Lieux'),
(417,'TUNNEL',array['sombre','route','montagne','train','passer'],'Lieux'),
(418,'PARIS',array['France','capitale','tour','Eiffel','Seine'],'Lieux'),
(419,'FRANCE',array['Paris','pays','drapeau','bleu','Europe'],'Lieux'),
(420,'ITALIE',array['pizza','pays','Rome','pâtes','botte'],'Lieux'),
(421,'POMPIER',array['feu','camion','rouge','sauver','eau'],'Métiers'),
(422,'POLICIER',array['uniforme','voiture','arrêter','voleur','loi'],'Métiers'),
(423,'MÉDECIN',array['malade','soigner','docteur','santé','hôpital'],'Métiers'),
(424,'INFIRMIÈRE',array['hôpital','soins','piqûre','malade','médecin'],'Métiers'),
(425,'DENTISTE',array['bouche','carie','fauteuil','soigner','sourire'],'Métiers'),
(426,'VÉTÉRINAIRE',array['animaux','soigner','chien','chat','malade'],'Métiers'),
(427,'MAÎTRESSE',array['école','classe','élèves','apprendre','tableau'],'Métiers'),
(428,'BOULANGER',array['pain','farine','baguette','four','matin'],'Métiers'),
(429,'PÂTISSIER',array['gâteau','dessert','sucre','crème','four'],'Métiers'),
(430,'CUISINIER',array['restaurant','chef','repas','plat','préparer'],'Métiers'),
(431,'SERVEUR',array['restaurant','table','commande','plateau','menu'],'Métiers'),
(432,'COIFFEUR',array['cheveux','couper','ciseaux','salon','tête'],'Métiers'),
(433,'FACTEUR',array['lettres','courrier','vélo','distribuer','colis'],'Métiers'),
(434,'CHAUFFEUR',array['conduire','bus','voiture','route','volant'],'Métiers'),
(435,'PILOTE',array['avion','conduire','ciel','course','voler'],'Métiers'),
(436,'MARIN',array['bateau','mer','port','naviguer','voyage'],'Métiers'),
(437,'FERMIER',array['animaux','champs','tracteur','vaches','campagne'],'Métiers'),
(438,'JARDINIER',array['fleurs','plantes','terre','arroser','herbe'],'Métiers'),
(439,'PEINTRE',array['couleurs','tableau','pinceau','mur','artiste'],'Métiers'),
(440,'ACTEUR',array['film','rôle','cinéma','jouer','scène'],'Métiers'),
(441,'CHANTEUR',array['musique','voix','micro','concert','scène'],'Métiers'),
(442,'DANSEUR',array['musique','bouger','scène','spectacle','pieds'],'Métiers'),
(443,'PHOTOGRAPHE',array['image','appareil','sourire','mariage','portrait'],'Métiers'),
(444,'VENDEUR',array['magasin','client','acheter','boutique','argent'],'Métiers'),
(445,'CAISSIÈRE',array['payer','courses','magasin','argent','client'],'Métiers'),
(446,'GARAGISTE',array['voiture','moteur','réparer','roue','panne'],'Métiers'),
(447,'PLOMBIER',array['eau','tuyau','fuite','réparer','robinet'],'Métiers'),
(448,'MAÇON',array['maison','mur','briques','construire','ciment'],'Métiers'),
(449,'ASTRONAUTE',array['espace','fusée','lune','planète','casque'],'Métiers'),
(450,'CLOWN',array['nez','rouge','cirque','drôle','rire'],'Métiers'),
(451,'VOITURE',array['roues','route','conduire','moteur','volant'],'Voyage'),
(452,'CAMION',array['grand','route','chauffeur','transport','roues'],'Voyage'),
(453,'BUS',array['école','arrêt','transport','ville','chauffeur'],'Voyage'),
(454,'TRAIN',array['rails','gare','wagon','voyage','billet'],'Voyage'),
(455,'AVION',array['ciel','voyage','ailes','pilote','aéroport'],'Voyage'),
(456,'BATEAU',array['mer','pêche','voile','port','naviguer'],'Voyage'),
(457,'MOTO',array['roues','casque','moteur','route','deux'],'Voyage'),
(458,'TAXI',array['voiture','payer','chauffeur','ville','course'],'Voyage'),
(459,'MÉTRO',array['ville','station','train','tunnel','Paris'],'Voyage'),
(460,'TRAMWAY',array['rails','ville','transport','arrêt','électrique'],'Voyage'),
(461,'TROTTINETTE',array['roues','pied','guidon','pousser','enfant'],'Voyage'),
(462,'TRACTEUR',array['ferme','champs','roues','campagne','tirer'],'Voyage'),
(463,'HÉLICOPTÈRE',array['ciel','voler','hélice','pilote','bruit'],'Voyage'),
(464,'FUSÉE',array['espace','lune','décoller','ciel','feu'],'Voyage'),
(465,'AMBULANCE',array['hôpital','sirène','malade','urgence','transport'],'Voyage'),
(466,'CARAVANE',array['camping','vacances','voiture','dormir','roues'],'Voyage'),
(467,'VÉLO',array['roues','pédales','guidon','casque','rouler'],'Voyage'),
(468,'VOLANT',array['voiture','conduire','tourner','mains','rond'],'Voyage'),
(469,'ROUE',array['pneu','rond','tourner','vélo','voiture'],'Voyage'),
(470,'FEU',array['rouge','vert','orange','route','stop'],'Voyage'),
(471,'FOOTBALL',array['sport','pied','but','équipe','match'],'Sport'),
(472,'BASKET',array['sport','ballon','main','sauter','équipe'],'Sport'),
(473,'TENNIS',array['raquette','balle','filet','jaune','court'],'Sport'),
(474,'RUGBY',array['ballon','ovale','équipe','essai','terrain'],'Sport'),
(475,'NATATION',array['piscine','eau','nager','sport','maillot'],'Sport'),
(476,'SKI',array['neige','montagne','glisser','hiver','bâtons'],'Sport'),
(477,'SURF',array['vague','planche','mer','plage','glisser'],'Sport'),
(478,'JUDO',array['ceinture','blanc','tapis','combat','kimono'],'Sport'),
(479,'BOXE',array['gants','ring','poing','combat','frapper'],'Sport'),
(480,'GOLF',array['balle','trou','vert','club','terrain'],'Sport'),
(481,'DANSE',array['musique','bouger','pieds','rythme','ballerine'],'Sport'),
(482,'COURSE',array['courir','vite','départ','gagner','arrivée'],'Sport'),
(483,'ESCALADE',array['grimper','mur','corde','haut','montagne'],'Sport'),
(484,'GYMNASTIQUE',array['souple','équilibre','tapis','roue','poutre'],'Sport'),
(485,'BALLON',array['rond','gonfler','pied','jouer','air'],'Sport'),
(486,'RAQUETTE',array['tennis','balle','manche','filet','frapper'],'Sport'),
(487,'MÉDAILLE',array['or','gagner','cou','argent','champion'],'Sport'),
(488,'COUPE',array['gagner','trophée','victoire','équipe','finale'],'Sport'),
(489,'ARBITRE',array['sifflet','match','faute','carton','règles'],'Sport'),
(490,'GARDIEN',array['but','ballon','arrêter','gants','équipe'],'Sport'),
(491,'PIANO',array['instrument','noir','blanc','jouer','doigts'],'Musique'),
(492,'GUITARE',array['cordes','jouer','électrique','musique','mains'],'Musique'),
(493,'BATTERIE',array['baguettes','rythme','taper','bruit','tambour'],'Musique'),
(494,'FLÛTE',array['souffler','trous','bouche','instrument','école'],'Musique'),
(495,'VIOLON',array['cordes','archet','épaule','jouer','instrument'],'Musique'),
(496,'TAMBOUR',array['taper','mains','rythme','baguettes','bruit'],'Musique'),
(497,'MICRO',array['voix','chanter','parler','scène','son'],'Musique'),
(498,'CONCERT',array['musique','scène','public','chanteur','billets'],'Musique'),
(499,'CHANSON',array['paroles','musique','voix','écouter','refrain'],'Musique'),
(500,'RADIO',array['musique','voiture','écouter','station','son'],'Musique'),
(501,'TÉLÉPHONE',array['appeler','message','portable','numéro','écran'],'Technologie'),
(502,'ORDINATEUR',array['clavier','souris','écran','travail','internet'],'Technologie'),
(503,'TÉLÉVISION',array['écran','regarder','télécommande','film','salon'],'Technologie'),
(504,'TABLETTE',array['écran','tactile','portable','jeux','doigts'],'Technologie'),
(505,'CLAVIER',array['touches','lettres','écrire','ordinateur','taper'],'Technologie'),
(506,'ÉCRAN',array['regarder','image','ordinateur','télévision','noir'],'Technologie'),
(507,'TÉLÉCOMMANDE',array['boutons','chaîne','changer','canapé','volume'],'Technologie'),
(508,'CASQUE',array['oreilles','musique','écouter','tête','son'],'Technologie'),
(509,'INTERNET',array['réseau','connexion','ordinateur','site','wifi'],'Technologie'),
(510,'CHARGEUR',array['prise','téléphone','câble','batterie','brancher'],'Technologie'),
(511,'POUPÉE',array['fille','jouet','bébé','cheveux','robe'],'Jeux'),
(512,'PELUCHE',array['ours','doux','enfant','dormir','câlin'],'Jeux'),
(513,'PUZZLE',array['pièces','image','assembler','jeu','carton'],'Jeux'),
(514,'DOMINO',array['points','noir','blanc','poser','tomber'],'Jeux'),
(515,'DÉ',array['six','points','lancer','cube','hasard'],'Jeux'),
(516,'BILLES',array['rondes','verre','cour','école','jouer'],'Jeux'),
(517,'TOBOGGAN',array['glisser','parc','descendre','enfants','monter'],'Jeux'),
(518,'BALANÇOIRE',array['pousser','parc','enfants','assis','haut'],'Jeux'),
(519,'MANÈGE',array['tourner','chevaux','fête','enfants','musique'],'Jeux'),
(520,'CACHETTE',array['trouver','chercher','secret','jeu','compter'],'Jeux'),
(521,'SOLEIL',array['rond','chaud','ciel','été','lumière'],'Général'),
(522,'LUNE',array['nuit','ciel','ronde','étoiles','blanc'],'Général'),
(523,'ÉTOILE',array['ciel','nuit','briller','cinq','branches'],'Général'),
(524,'NUAGE',array['blanc','ciel','pluie','gris','coton'],'Général'),
(525,'PLUIE',array['eau','tomber','mouillé','gouttes','ciel'],'Général'),
(526,'NEIGE',array['blanc','froid','hiver','tomber','flocons'],'Général'),
(527,'VENT',array['souffler','air','feuilles','fort','cheveux'],'Général'),
(528,'ORAGE',array['tonnerre','éclair','pluie','bruit','ciel'],'Général'),
(529,'ÉCLAIR',array['lumière','orage','ciel','rapide','bruit'],'Général'),
(530,'MER',array['eau','plage','vagues','sel','bleu'],'Général'),
(531,'VAGUE',array['mer','eau','surf','plage','rouler'],'Général'),
(532,'SABLE',array['plage','château','jaune','grains','désert'],'Général'),
(533,'RIVIÈRE',array['eau','couler','poisson','pont','nager'],'Général'),
(534,'LAC',array['eau','montagne','bateau','nager','calme'],'Général'),
(535,'ARBRE',array['feuilles','tronc','branches','forêt','bois'],'Général'),
(536,'FLEUR',array['pétales','jardin','parfum','couleur','bouquet'],'Général'),
(537,'ROSE',array['fleur','rouge','épines','amour','bouquet'],'Général'),
(538,'HERBE',array['verte','jardin','pelouse','couper','vache'],'Général'),
(539,'FEUILLE',array['arbre','verte','automne','tomber','branche'],'Général'),
(540,'PIERRE',array['dure','caillou','grise','sol','mur'],'Général'),
(541,'TERRE',array['planète','sol','marron','jardin','monde'],'Général'),
(542,'VOLCAN',array['lave','montagne','feu','chaud','explosion'],'Général'),
(543,'FUMÉE',array['feu','gris','cheminée','air','noir'],'Général'),
(544,'FLAMME',array['feu','bougie','chaud','brûler','orange'],'Général'),
(545,'HIVER',array['froid','neige','saison','Noël','manteau'],'Général'),
(546,'ÉTÉ',array['chaud','soleil','vacances','plage','saison'],'Général'),
(547,'PRINTEMPS',array['fleurs','saison','soleil','avril','jardin'],'Général'),
(548,'AUTOMNE',array['feuilles','saison','tomber','orange','arbres'],'Général'),
(549,'MATIN',array['réveil','lever','soleil','dormir','déjeuner'],'Général'),
(550,'NUIT',array['dormir','noir','lune','étoiles','soir'],'Général'),
(551,'NOËL',array['hiver','cadeaux','décembre','père','fête'],'Général'),
(552,'ANNIVERSAIRE',array['amis','bougies','âge','cadeaux','fête'],'Général'),
(553,'MARIAGE',array['robe','blanc','amour','bague','couple'],'Général'),
(554,'VACANCES',array['voyage','école','été','repos','partir'],'Général'),
(555,'FAMILLE',array['parents','enfants','maison','frère','sœur'],'Général'),
(556,'MAMAN',array['mère','papa','enfant','bébé','femme'],'Général'),
(557,'PAPA',array['père','maman','enfant','bébé','homme'],'Général'),
(558,'BÉBÉ',array['petit','couche','pleurer','lait','biberon'],'Général'),
(559,'FRÈRE',array['sœur','garçon','famille','parents','enfant'],'Général'),
(560,'SŒUR',array['frère','fille','famille','parents','enfant'],'Général'),
(561,'AMI',array['copain','jouer','école','ensemble','meilleur'],'Général'),
(562,'TÊTE',array['cheveux','visage','cou','cerveau','haut'],'Général'),
(563,'CHEVEUX',array['tête','couper','coiffeur','longs','brosse'],'Général'),
(564,'ŒIL',array['voir','regarder','visage','lunettes','yeux'],'Général'),
(565,'NEZ',array['sentir','visage','bouche','odeur','respirer'],'Général'),
(566,'BOUCHE',array['manger','lèvres','parler','dents','visage'],'Général'),
(567,'DENT',array['blanc','bouche','sourire','brosse','carie'],'Général'),
(568,'LANGUE',array['bouche','goût','tirer','rose','parler'],'Général'),
(569,'OREILLE',array['entendre','écouter','son','tête','bruit'],'Général'),
(570,'MAIN',array['doigts','bras','tenir','gauche','droite'],'Général'),
(571,'DOIGT',array['main','cinq','bague','ongle','montrer'],'Général'),
(572,'BRAS',array['main','épaule','coude','corps','long'],'Général'),
(573,'JAMBE',array['pied','marcher','genou','courir','pantalon'],'Général'),
(574,'PIED',array['chaussure','marcher','jambe','orteils','chaussette'],'Général'),
(575,'VENTRE',array['manger','faim','nombril','mal','corps'],'Général'),
(576,'CŒUR',array['amour','rouge','battre','poitrine','sang'],'Général'),
(577,'SOURIRE',array['bouche','dents','heureux','visage','photo'],'Général'),
(578,'BISOU',array['lèvres','joue','amour','bouche','embrasser'],'Général'),
(579,'CÂLIN',array['bras','serrer','amour','doux','tendresse'],'Général'),
(580,'RÊVE',array['dormir','nuit','sommeil','imaginer','lit'],'Général'),
(581,'DORMIR',array['lit','nuit','yeux','repos','oreiller'],'Général'),
(582,'MANGER',array['faim','bouche','repas','nourriture','table'],'Général'),
(583,'BOIRE',array['soif','verre','eau','bouche','bouteille'],'Général'),
(584,'COURIR',array['vite','jambes','sport','marcher','course'],'Général'),
(585,'SAUTER',array['haut','pieds','air','corde','bondir'],'Général'),
(586,'NAGER',array['piscine','eau','mer','bras','maillot'],'Général'),
(587,'CHANTER',array['voix','musique','micro','chanson','paroles'],'Général'),
(588,'DESSINER',array['crayon','feuille','papier','couleurs','image'],'Général'),
(589,'ÉCRIRE',array['stylo','papier','lettres','mots','cahier'],'Général'),
(590,'LIRE',array['livre','pages','histoire','mots','yeux'],'Général'),
(591,'PLEURER',array['larmes','triste','yeux','bébé','mal'],'Général'),
(592,'RIRE',array['drôle','blague','bouche','humour','joie'],'Général'),
(593,'ROUGE',array['couleur','tomate','sang','feu','fraise'],'Général'),
(594,'BLEU',array['couleur','ciel','mer','eau','yeux'],'Général'),
(595,'JAUNE',array['couleur','soleil','citron','banane','poussin'],'Général'),
(596,'VERT',array['couleur','herbe','arbre','feuille','nature'],'Général'),
(597,'BLANC',array['couleur','neige','lait','propre','clair'],'Général'),
(598,'NOIR',array['couleur','nuit','sombre','peur','obscurité'],'Général'),
(599,'ROND',array['cercle','forme','ballon','roue','tourner'],'Général'),
(600,'CARRÉ',array['côtés','quatre','forme','angles','dessin'],'Général');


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
