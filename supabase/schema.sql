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
insert into public.cards(id,word,forbidden,category) values (1,'KIMCHI',array['Corée','chou','fermentation','piment','condiment'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (2,'TEMPEH',array['soja','Indonésie','fermentation','végétarien','bloc'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (3,'CROISSANT',array['beurre','boulangerie','petit-déjeuner','viennoiserie','lune'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (4,'FROMAGE',array['lait','camembert','odeur','vache','plateau'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (5,'SUSHI',array['Japon','riz','poisson cru','baguettes','saumon'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (6,'GYOZA',array['japonais','ravioli','farce','poêle','ravioles'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (7,'BAGUETTE',array['pain','boulangerie','France','croustillant','tradition'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (8,'CHUTNEY',array['condiment','mangue','vinaigre','Inde','sucré'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (9,'CAFÉ',array['noir','expresso','matin','tasse','serré'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (10,'SOUPE',array['légumes','chaud','bol','potage','cuillère'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (11,'SALADE',array['verte','laitue','vinaigrette','crudités','saladier'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (12,'CRÊPE',array['Chandeleur','Bretagne','poêle','Nutella','sucre'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (13,'POPCORN',array['maïs','cinéma','salé','sachet','éclater'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (14,'MIEL',array['abeille','ruche','sucré','doré','pot'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (15,'AÏKIDO',array['Japon','kimono','tatami','projection','défense'],'Sport');
insert into public.cards(id,word,forbidden,category) values (16,'SLALOM',array['piquets','ski','enchaîner','virages','portes'],'Sport');
insert into public.cards(id,word,forbidden,category) values (17,'NATATION',array['piscine','nager','brasse','eau','maillot'],'Sport');
insert into public.cards(id,word,forbidden,category) values (18,'BOXE',array['gants','ring','KO','poing','combat'],'Sport');
insert into public.cards(id,word,forbidden,category) values (19,'SKI',array['neige','montagne','pistes','hiver','bâtons'],'Sport');
insert into public.cards(id,word,forbidden,category) values (20,'VÉLO',array['pédales','roues','guidon','cycliste','route'],'Sport');
insert into public.cards(id,word,forbidden,category) values (21,'BASKET',array['panier','ballon','dribble','NBA','terrain'],'Sport');
insert into public.cards(id,word,forbidden,category) values (22,'MARATHON',array['courir','kilomètres','endurance','coureur','épuisant'],'Sport');
insert into public.cards(id,word,forbidden,category) values (23,'JUDO',array['kimono','ceinture','tatami','Japon','prise'],'Sport');
insert into public.cards(id,word,forbidden,category) values (24,'GOLF',array['club','trou','balle','parcours','green'],'Sport');
insert into public.cards(id,word,forbidden,category) values (25,'SURF',array['vague','planche','océan','Hawaï','équilibre'],'Sport');
insert into public.cards(id,word,forbidden,category) values (26,'ESCALADE',array['mur','corde','falaise','grimper','prises'],'Sport');
insert into public.cards(id,word,forbidden,category) values (27,'RUGBY',array['ovale','mêlée','essai','plaquage','quinze'],'Sport');
insert into public.cards(id,word,forbidden,category) values (28,'PATINAGE',array['glace','lames','tourner','artistique','patinoire'],'Sport');
insert into public.cards(id,word,forbidden,category) values (29,'AXOLOTL',array['salamandre','Mexique','branchies','aquatique','régénération'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (30,'NARVAL',array['corne','Arctique','licorne','baleine','défense'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (31,'PINGOUIN',array['banquise','froid','glace','nager','Antarctique'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (32,'REQUIN',array['dents','océan','aileron','dangereux','mâchoires'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (33,'ARAIGNÉE',array['toile','pattes','peur','insecte','huit'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (34,'TAMANOIR',array['fourmis','langue','museau','fourmilier','termites'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (35,'CAPYBARA',array['rongeur','eau','Amazonie','herbe','gros'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (36,'PAPILLON',array['ailes','chenille','fleurs','coloré','voler'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (37,'SERPENT',array['venin','ramper','écailles','siffler','cobra'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (38,'KANGOUROU',array['Australie','poche','sauter','bébé','marsupial'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (39,'HIBOU',array['nuit','yeux','arbre','hululer','rapace'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (40,'ABEILLE',array['miel','ruche','piquer','butiner','reine'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (41,'CHAMEAU',array['désert','bosses','Sahara','caravane','soif'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (42,'TORTUE',array['carapace','lente','mer','longévité','pattes'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (43,'PASSOIRE',array['égoutter','pâtes','trous','cuisine','eau'],'Objets');
insert into public.cards(id,word,forbidden,category) values (44,'ÉCUMOIRE',array['mousse','cuillère','perforée','bouillon','retirer'],'Objets');
insert into public.cards(id,word,forbidden,category) values (45,'MOUSTIQUAIRE',array['insectes','filet','fenêtre','lit','piqûre'],'Objets');
insert into public.cards(id,word,forbidden,category) values (46,'MÉDAILLON',array['bijou','pendentif','portrait','collier','ovale'],'Objets');
insert into public.cards(id,word,forbidden,category) values (47,'VALISE',array['voyage','bagage','roulettes','remplir','aéroport'],'Objets');
insert into public.cards(id,word,forbidden,category) values (48,'BOUGIE',array['flamme','cire','souffler','anniversaire','mèche'],'Objets');
insert into public.cards(id,word,forbidden,category) values (49,'ÉCHELLE',array['monter','barreaux','hauteur','peintre','appuyer'],'Objets');
insert into public.cards(id,word,forbidden,category) values (50,'MARTEAU',array['clou','taper','outil','manche','bricolage'],'Objets');
insert into public.cards(id,word,forbidden,category) values (51,'OREILLER',array['dormir','tête','lit','plume','doux'],'Objets');
insert into public.cards(id,word,forbidden,category) values (52,'CISEAUX',array['couper','lames','papier','deux trous','coiffeur'],'Objets');
insert into public.cards(id,word,forbidden,category) values (53,'MANIVELLE',array['tourner','poignée','mécanisme','rotation','cric'],'Objets');
insert into public.cards(id,word,forbidden,category) values (54,'AIMANT',array['attirer','métal','frigo','pôle','magnétique'],'Objets');
insert into public.cards(id,word,forbidden,category) values (55,'DENTIFRICE',array['dents','tube','brosse','menthe','hygiène'],'Objets');
insert into public.cards(id,word,forbidden,category) values (56,'POLICIER',array['uniforme','arrêter','menottes','crime','sirène'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (57,'LUTHIER',array['violon','guitare','instruments','cordes','atelier'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (58,'RELIEUR',array['livre','couverture','pages','artisan','cuir'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (59,'BOULANGER',array['pain','four','farine','croissant','fournil'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (60,'PILOTE',array['avion','cockpit','voler','commandant','atterrir'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (61,'JARDINIER',array['plantes','tondre','fleurs','arroser','pelouse'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (62,'COIFFEUR',array['cheveux','ciseaux','salon','couper','shampoing'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (63,'SOUFFLEUR',array['verre','théâtre','réplique','tube','feu'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (64,'VÉTÉRINAIRE',array['animaux','soigner','chien','cabinet','piqûre'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (65,'JOURNALISTE',array['article','micro','presse','enquête','reportage'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (66,'SERVEUR',array['restaurant','plateau','commande','pourboire','table'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (67,'ARCHITECTE',array['plans','bâtiment','dessiner','maison','construire'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (68,'CLOÎTRE',array['galerie','monastère','moines','cour','arcades'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (69,'VERRIÈRE',array['vitres','toit','lumière','serre','atelier'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (70,'ESTUAIRE',array['fleuve','mer','embouchure','marées','eau'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (71,'AÉROPORT',array['avion','bagages','décollage','terminal','douane'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (72,'LAGUNE',array['eau','mer','sable','côte','Venise'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (73,'DÉSERT',array['sable','chaud','dunes','Sahara','soif'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (74,'BIBLIOTHÈQUE',array['livres','silence','emprunter','étagères','lecture'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (75,'SUPERMARCHÉ',array['courses','caddie','caisse','rayons','produits'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (76,'ABATTOIR',array['viande','animaux','bétail','tuer','boucher'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (77,'CHÂTEAU',array['roi','tours','moyen âge','douves','pierre'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (78,'PHARE',array['mer','lumière','bateau','rocher','tourner'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (79,'VOLCAN',array['lave','éruption','cratère','montagne','magma'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (80,'ROBOT',array['métal','humanoïde','programmé','usine','intelligence'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (81,'INTERNET',array['réseau','navigateur','connexion','web','Google'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (82,'ORDINATEUR',array['clavier','écran','souris','bureau','portable'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (83,'DRONE',array['voler','caméra','télécommande','hélices','aérien'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (84,'IMPRIMANTE',array['papier','encre','feuille','bureau','copie'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (85,'CLAVIER',array['touches','taper','lettres','azerty','ordinateur'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (86,'WIFI',array['connexion','réseau','sans fil','box','code'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (87,'BATTERIE',array['charger','énergie','câble','pourcentage','autonomie'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (88,'ÉCRAN',array['afficher','pixels','regarder','tactile','lumineux'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (89,'SATELLITE',array['espace','orbite','signal','GPS','lancer'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (90,'BOBINE',array['fil','rouleau','cuivre','cinéma','enrouler'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (91,'CINÉMA',array['film','écran','salle','popcorn','séance'],'Films');
insert into public.cards(id,word,forbidden,category) values (92,'ZOMBIE',array['mort-vivant','cerveau','apocalypse','marcher','horreur'],'Films');
insert into public.cards(id,word,forbidden,category) values (93,'VAMPIRE',array['sang','dents','nuit','Dracula','cercueil'],'Films');
insert into public.cards(id,word,forbidden,category) values (94,'SUPERHÉROS',array['cape','pouvoirs','sauver','masque','Marvel'],'Films');
insert into public.cards(id,word,forbidden,category) values (95,'OSCAR',array['statuette','récompense','Hollywood','cérémonie','meilleur'],'Films');
insert into public.cards(id,word,forbidden,category) values (96,'SYNOPSIS',array['résumé','intrigue','scénario','histoire','présentation'],'Films');
insert into public.cards(id,word,forbidden,category) values (97,'SCÉNARIO',array['histoire','écrire','dialogue','film','script'],'Films');
insert into public.cards(id,word,forbidden,category) values (98,'RÉALISATEUR',array['film','action','caméra','diriger','tournage'],'Films');
insert into public.cards(id,word,forbidden,category) values (99,'NOSFERATU',array['vampire','Murnau','muet','Dracula','ombre'],'Films');
insert into public.cards(id,word,forbidden,category) values (100,'MATILDA',array['école','Dahl','télékinésie','livres','directrice'],'Films');
insert into public.cards(id,word,forbidden,category) values (101,'CHAPLIN',array['Charlot','muet','chapeau','canne','moustache'],'Films');
insert into public.cards(id,word,forbidden,category) values (102,'GREMLINS',array['Gizmo','monstres','minuit','eau','Noël'],'Films');
insert into public.cards(id,word,forbidden,category) values (103,'OSTINATO',array['motif','répéter','musique','rythme','boucle'],'Musique');
insert into public.cards(id,word,forbidden,category) values (104,'CONTRETEMPS',array['rythme','syncope','temps faible','inattendu','musique'],'Musique');
insert into public.cards(id,word,forbidden,category) values (105,'VIOLON',array['archet','cordes','orchestre','classique','menton'],'Musique');
insert into public.cards(id,word,forbidden,category) values (106,'TROMPETTE',array['cuivre','souffler','jazz','pistons','fanfare'],'Musique');
insert into public.cards(id,word,forbidden,category) values (107,'KARAOKÉ',array['chanter','micro','paroles','écran','bar'],'Musique');
insert into public.cards(id,word,forbidden,category) values (108,'GLISSANDO',array['notes','glisser','harpe','piano','montée'],'Musique');
insert into public.cards(id,word,forbidden,category) values (109,'ÉCOUTEURS',array['oreilles','musique','fil','écouter','petits'],'Musique');
insert into public.cards(id,word,forbidden,category) values (110,'ORCHESTRE',array['musiciens','chef','symphonie','classique','instruments'],'Musique');
insert into public.cards(id,word,forbidden,category) values (111,'RAP',array['rimes','flow','hip-hop','textes','freestyle'],'Musique');
insert into public.cards(id,word,forbidden,category) values (112,'TAMBOUR',array['frapper','peau','rythme','baguettes','percussion'],'Musique');
insert into public.cards(id,word,forbidden,category) values (113,'CHANTEUR',array['voix','scène','micro','album','star'],'Musique');
insert into public.cards(id,word,forbidden,category) values (114,'ÉCHECS',array['roi','dame','damier','stratégie','cavalier'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (115,'PUZZLE',array['pièces','image','assembler','patience','carton'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (116,'DÉS',array['lancer','six','faces','hasard','cube'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (117,'DOMINO',array['pièces','points','chute','aligner','rectangle'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (118,'ANAGRAMME',array['lettres','mélanger','mot','ordre','permutation'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (119,'MANETTE',array['console','boutons','joysticks','jouer','vibration'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (120,'BILLARD',array['boules','queue','table','trous','vert'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (121,'FLÉCHETTES',array['cible','lancer','bar','pointes','centre'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (122,'MONOPOLY',array['plateau','argent','rue','hôtel','prison'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (123,'SUDOKU',array['chiffres','grille','logique','neuf','cases'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (124,'LOTO',array['numéros','tirage','gagner','boules','jackpot'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (125,'AVION',array['voler','ailes','hôtesse','décoller','nuages'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (126,'PASSEPORT',array['document','photo','frontière','tampon','identité'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (127,'HÔTEL',array['chambre','nuit','réception','étoiles','réserver'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (128,'TRAIN',array['rails','gare','wagon','contrôleur','quai'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (129,'CROISIÈRE',array['bateau','mer','cabine','escale','luxe'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (130,'CAMPING',array['tente','nature','caravane','feu','moustiques'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (131,'SAFARI',array['Afrique','animaux','jeep','observer','brousse'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (132,'BOUSSOLE',array['nord','aiguille','direction','orientation','perdu'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (133,'DOUANE',array['contrôle','frontière','bagages','agent','déclarer'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (134,'SOUVENIR',array['rapporter','boutique','cadeau','mémoire','vacances'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (135,'AUTOSTOP',array['pouce','route','voiture','gratuit','inconnu'],'Voyage');
insert into public.cards(id,word,forbidden,category) values (136,'MIRAGE',array['illusion','désert','chaleur','oasis','optique'],'Général');
insert into public.cards(id,word,forbidden,category) values (137,'LUCIOLE',array['lumière','insecte','nuit','briller','été'],'Général');
insert into public.cards(id,word,forbidden,category) values (138,'VACANCES',array['repos','été','partir','plage','congés'],'Général');
insert into public.cards(id,word,forbidden,category) values (139,'PIRATE',array['bateau','trésor','crochet','perroquet','borgne'],'Général');
insert into public.cards(id,word,forbidden,category) values (140,'FRISSON',array['froid','peur','picotement','trembler','émotion'],'Général');
insert into public.cards(id,word,forbidden,category) values (141,'NOËL',array['sapin','cadeaux','décembre','cheminée','renne'],'Général');
insert into public.cards(id,word,forbidden,category) values (142,'PLUIE',array['eau','nuages','averse','mouillé','gouttes'],'Général');
insert into public.cards(id,word,forbidden,category) values (143,'RÊVE',array['dormir','nuit','cauchemar','imaginer','sommeil'],'Général');
insert into public.cards(id,word,forbidden,category) values (144,'FANTÔME',array['drap','hanter','peur','invisible','château'],'Général');
insert into public.cards(id,word,forbidden,category) values (145,'IRIS',array['œil','pupille','fleur','couleur','cornée'],'Général');
insert into public.cards(id,word,forbidden,category) values (146,'SORCIÈRE',array['balai','chapeau','potion','magie','chaudron'],'Général');
insert into public.cards(id,word,forbidden,category) values (147,'DRAPEAU',array['pays','couleurs','mât','hisser','nation'],'Général');
insert into public.cards(id,word,forbidden,category) values (148,'TRÉSOR',array['butin','coffre','pirate','carte','caché'],'Général');
insert into public.cards(id,word,forbidden,category) values (149,'BÉBÉ',array['biberon','couches','pleurer','naissance','berceau'],'Général');
insert into public.cards(id,word,forbidden,category) values (150,'BOUSCULADE',array['foule','pousser','panique','chute','mouvement'],'Général');
insert into public.cards(id,word,forbidden,category) values (151,'PANGOLIN',array['écailles','fourmis','rouler','mammifère','carapace'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (152,'CARACAL',array['félin','oreilles','lynx','désert','touffes'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (153,'CHEVAL',array['galop','crinière','selle','écurie','hennir'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (154,'VACHE',array['lait','pré','meugler','pis','ferme'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (155,'COCHON',array['rose','boue','groin','ferme','grogner'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (156,'MOUTON',array['laine','tondre','bêler','troupeau','berger'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (157,'POULE',array['œuf','caqueter','basse-cour','plumes','coq'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (158,'CANARD',array['bec','étang','coin-coin','palmes','plumes'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (159,'LAPIN',array['carotte','oreilles','terrier','sauter','clapier'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (160,'SOURIS',array['fromage','petite','trou','queue','piège'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (161,'ÉCUREUIL',array['noisette','arbre','queue','roux','grimper'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (162,'RENARD',array['rusé','terrier','roux','forêt','poule'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (163,'LOUP',array['meute','hurler','forêt','croc','sauvage'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (164,'OURS',array['miel','hibernation','poilu','forêt','griffes'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (165,'SINGE',array['banane','jungle','grimper','malin','queue'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (166,'ZÈBRE',array['rayures','savane','noir','blanc','galoper'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (167,'HIPPOPOTAME',array['eau','gros','Afrique','gueule','boue'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (168,'RHINOCÉROS',array['corne','gris','charge','savane','épais'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (169,'CROCODILE',array['mâchoire','marais','dents','reptile','Nil'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (170,'GRENOUILLE',array['coasser','mare','sauter','verte','nénuphar'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (171,'ESCARGOT',array['coquille','lent','bave','jardin','antennes'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (172,'FOURMI',array['colonie','minuscule','travailleuse','reine','nid'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (173,'MOUSTIQUE',array['piquer','bourdonner','sang','été','démangeaison'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (174,'COCCINELLE',array['points','rouge','porte-bonheur','insecte','envoler'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (175,'PERROQUET',array['parler','couleurs','perchoir','bec','tropical'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (176,'AIGLE',array['rapace','serres','altitude','majestueux','vue'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (177,'PAON',array['roue','plumes','bleu','fier','cri'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (178,'AUTRUCHE',array['courir','sable','grande','œuf','plumes'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (179,'BALEINE',array['océan','géante','jet','plancton','chant'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (180,'PIEUVRE',array['tentacules','encre','océan','ventouses','huit'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (181,'MÉDUSE',array['piquer','transparente','mer','flotter','gélatineuse'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (182,'HÉRISSON',array['piquants','boule','nuit','jardin','lent'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (183,'FENNEC',array['renard','désert','oreilles','Sahara','sable'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (184,'TAUPE',array['creuser','aveugle','jardin','galerie','monticule'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (185,'LAMA',array['crachat','Pérou','laine','montagne','andin'],'Animaux');
insert into public.cards(id,word,forbidden,category) values (186,'PAIN',array['mie','croûte','tartine','four','tranche'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (187,'BEURRE',array['tartiner','jaune','laitier','motte','doux'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (188,'CONFITURE',array['fraise','pot','sucrée','tartine','cuillère'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (189,'YAOURT',array['pot','nature','laitier','cuillère','frigo'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (190,'ŒUF',array['coquille','jaune','poule','omelette','dur'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (191,'PÂTES',array['italien','bolognaise','spaghetti','cuire','sauce'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (192,'RIZ',array['grain','blanc','Asie','cuire','basmati'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (193,'FRITES',array['patate','huile','ketchup','croustillant','sachet'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (194,'KETCHUP',array['rouge','tomate','flacon','sauce','frites'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (195,'MOUTARDE',array['jaune','piquant','Dijon','sauce','pot'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (196,'SEL',array['blanc','mer','assaisonner','grain','salière'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (197,'POIVRE',array['moulin','noir','épice','éternuer','grain'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (198,'SUCRE',array['blanc','morceau','doux','canne','café'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (199,'CITRON',array['jaune','acide','presser','zeste','agrume'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (200,'BANANE',array['jaune','peau','singe','courbée','régime'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (201,'POMME',array['rouge','croquer','verger','trognon','Newton'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (202,'FRAISE',array['rouge','Tagada','printemps','panier','chantilly'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (203,'PASTÈQUE',array['vert','rouge','pépins','été','tranche'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (204,'ANANAS',array['tropical','piquant','jaune','couronne','exotique'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (205,'RAISIN',array['grappe','vin','vigne','grains','violet'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (206,'CAROTTE',array['orange','lapin','racine','râpée','potager'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (207,'TOMATE',array['rouge','salade','sauce','jardin','ronde'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (208,'PATATE',array['purée','terre','éplucher','frites','féculent'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (209,'OIGNON',array['pleurer','couches','blanc','soupe','éplucher'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (210,'AIL',array['gousse','odeur','vampire','écraser','cuisine'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (211,'CHAMPIGNON',array['forêt','cueillir','chapeau','bolet','poêle'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (212,'STEAK',array['viande','saignant','grillé','bœuf','poêle'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (213,'POULET',array['rôti','blanc','ferme','cuisse','four'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (214,'POISSON',array['arête','mer','pêcheur','écailles','vendredi'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (215,'CREVETTE',array['rose','mer','décortiquer','apéritif','cocktail'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (216,'SANDWICH',array['jambon','pain','midi','emporter','triangle'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (217,'GÂTEAU',array['bougies','four','pâtisserie','part','anniversaire'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (218,'BONBON',array['sucré','enfant','sachet','dents','Halloween'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (219,'CHIPS',array['sachet','sel','croquant','apéritif','patate'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (220,'LIMONADE',array['bulles','sucré','citron','frais','verre'],'Nourriture');
insert into public.cards(id,word,forbidden,category) values (221,'GODET',array['récipient','peinture','petit pot','pelleteuse','aquarelle'],'Objets');
insert into public.cards(id,word,forbidden,category) values (222,'MOULINET',array['pêche','bobine','fil','canne','enrouler'],'Objets');
insert into public.cards(id,word,forbidden,category) values (223,'LORGNETTE',array['lunette','théâtre','œil','observer','grossir'],'Objets');
insert into public.cards(id,word,forbidden,category) values (224,'FLACON',array['bouteille','parfum','verre','liquide','bouchon'],'Objets');
insert into public.cards(id,word,forbidden,category) values (225,'ARMOIRE',array['vêtements','portes','chambre','ranger','penderie'],'Objets');
insert into public.cards(id,word,forbidden,category) values (226,'LAMPE',array['lumière','ampoule','allumer','bureau','abat-jour'],'Objets');
insert into public.cards(id,word,forbidden,category) values (227,'HORLOGE',array['heure','aiguilles','mur','tic-tac','cadran'],'Objets');
insert into public.cards(id,word,forbidden,category) values (228,'CLÉ',array['serrure','porte','trousseau','ouvrir','perdue'],'Objets');
insert into public.cards(id,word,forbidden,category) values (229,'PORTEFEUILLE',array['argent','cartes','poche','cuir','billets'],'Objets');
insert into public.cards(id,word,forbidden,category) values (230,'CARTABLE',array['école','bretelles','livres','dos','enfant'],'Objets');
insert into public.cards(id,word,forbidden,category) values (231,'BALAI',array['sol','poussière','manche','sorcière','balayer'],'Objets');
insert into public.cards(id,word,forbidden,category) values (232,'SEAU',array['liquide','anse','plastique','remplir','sable'],'Objets');
insert into public.cards(id,word,forbidden,category) values (233,'ÉPONGE',array['absorber','vaisselle','mousse','jaune','essuyer'],'Objets');
insert into public.cards(id,word,forbidden,category) values (234,'SAVON',array['mousse','mains','laver','glissant','barre'],'Objets');
insert into public.cards(id,word,forbidden,category) values (235,'SERVIETTE',array['sécher','bain','coton','plage','éponge'],'Objets');
insert into public.cards(id,word,forbidden,category) values (236,'BROSSE',array['cheveux','poils','démêler','manche','coiffer'],'Objets');
insert into public.cards(id,word,forbidden,category) values (237,'RASOIR',array['barbe','lame','couper','mousse','visage'],'Objets');
insert into public.cards(id,word,forbidden,category) values (238,'PEIGNE',array['cheveux','dents','démêler','poche','plastique'],'Objets');
insert into public.cards(id,word,forbidden,category) values (239,'BOUTON',array['chemise','coudre','appuyer','trou','rond'],'Objets');
insert into public.cards(id,word,forbidden,category) values (240,'AIGUILLE',array['coudre','fil','piquer','chas','fine'],'Objets');
insert into public.cards(id,word,forbidden,category) values (241,'CORDE',array['nouer','tirer','chanvre','solide','attacher'],'Objets');
insert into public.cards(id,word,forbidden,category) values (242,'CLOU',array['marteau','planter','pointu','métal','planche'],'Objets');
insert into public.cards(id,word,forbidden,category) values (243,'VIS',array['métal','serrer','filetage','perceuse','fixer'],'Objets');
insert into public.cards(id,word,forbidden,category) values (244,'TOURNEVIS',array['plat','cruciforme','outil','serrer','manche'],'Objets');
insert into public.cards(id,word,forbidden,category) values (245,'PERCEUSE',array['trou','mur','bruyante','mèche','chantier'],'Objets');
insert into public.cards(id,word,forbidden,category) values (246,'PINCEAU',array['peinture','poils','toile','artiste','manche'],'Objets');
insert into public.cards(id,word,forbidden,category) values (247,'CRAYON',array['mine','papier','taille','gomme','écrire'],'Objets');
insert into public.cards(id,word,forbidden,category) values (248,'GOMME',array['effacer','crayon','blanche','frotter','papier'],'Objets');
insert into public.cards(id,word,forbidden,category) values (249,'RÈGLE',array['mesurer','droite','centimètres','plastique','trait'],'Objets');
insert into public.cards(id,word,forbidden,category) values (250,'CAHIER',array['pages','école','lignes','écrire','couverture'],'Objets');
insert into public.cards(id,word,forbidden,category) values (251,'AGRAFEUSE',array['feuilles','attacher','bureau','clic','métal'],'Objets');
insert into public.cards(id,word,forbidden,category) values (252,'ENVELOPPE',array['lettre','timbre','coller','poste','adresse'],'Objets');
insert into public.cards(id,word,forbidden,category) values (253,'TIMBRE',array['coller','poste','lettre','collection','dentelé'],'Objets');
insert into public.cards(id,word,forbidden,category) values (254,'BOCAL',array['verre','couvercle','conserve','cuisine','transparent'],'Objets');
insert into public.cards(id,word,forbidden,category) values (255,'BOUTEILLE',array['verre','bouchon','eau','vide','goulot'],'Objets');
insert into public.cards(id,word,forbidden,category) values (256,'CASSEROLE',array['cuire','manche','feu','eau','métal'],'Objets');
insert into public.cards(id,word,forbidden,category) values (257,'FOURCHETTE',array['dents','manger','couvert','piquer','métal'],'Objets');
insert into public.cards(id,word,forbidden,category) values (258,'COUTEAU',array['lame','couper','tranchant','manche','danger'],'Objets');
insert into public.cards(id,word,forbidden,category) values (259,'ASSIETTE',array['plate','repas','ronde','porcelaine','table'],'Objets');
insert into public.cards(id,word,forbidden,category) values (260,'SOUFFLET',array['air','cheminée','feu','accordéon','gonfler'],'Objets');
insert into public.cards(id,word,forbidden,category) values (261,'HANDBALL',array['ballon','but','sept','gardien','salle'],'Sport');
insert into public.cards(id,word,forbidden,category) values (262,'VOLLEY',array['filet','smash','sable','six','ballon'],'Sport');
insert into public.cards(id,word,forbidden,category) values (263,'BADMINTON',array['volant','raquette','filet','léger','salle'],'Sport');
insert into public.cards(id,word,forbidden,category) values (264,'ESCRIMEUR',array['fleuret','épée','masque','duel','sabreur'],'Sport');
insert into public.cards(id,word,forbidden,category) values (265,'ATHLÉTISME',array['piste','courir','stade','épreuves','médailles'],'Sport');
insert into public.cards(id,word,forbidden,category) values (266,'GYMNASTIQUE',array['poutre','souplesse','agrès','figures','tapis'],'Sport');
insert into public.cards(id,word,forbidden,category) values (267,'ÉQUITATION',array['cheval','selle','obstacle','cavalier','manège'],'Sport');
insert into public.cards(id,word,forbidden,category) values (268,'VOILE',array['bateau','vent','mer','régate','mât'],'Sport');
insert into public.cards(id,word,forbidden,category) values (269,'AVIRON',array['rame','bateau','rivière','équipe','cadence'],'Sport');
insert into public.cards(id,word,forbidden,category) values (270,'PLONGÉE',array['bouteille','masque','profondeur','palmes','corail'],'Sport');
insert into public.cards(id,word,forbidden,category) values (271,'KARATÉ',array['ceinture','kimono','coup','Japon','dojo'],'Sport');
insert into public.cards(id,word,forbidden,category) values (272,'LUTTE',array['tapis','corps','prise','gréco-romaine','force'],'Sport');
insert into public.cards(id,word,forbidden,category) values (273,'HALTÉROPHILIE',array['barre','poids','soulever','force','fonte'],'Sport');
insert into public.cards(id,word,forbidden,category) values (274,'MUSCULATION',array['salle','poids','biceps','séries','protéines'],'Sport');
insert into public.cards(id,word,forbidden,category) values (275,'YOGA',array['posture','respiration','tapis','zen','souplesse'],'Sport');
insert into public.cards(id,word,forbidden,category) values (276,'COURSE',array['vitesse','piste','chrono','départ','essoufflé'],'Sport');
insert into public.cards(id,word,forbidden,category) values (277,'SAUT',array['hauteur','élan','barre','atterrir','perche'],'Sport');
insert into public.cards(id,word,forbidden,category) values (278,'JAVELOT',array['lancer','pointe','stade','distance','bras'],'Sport');
insert into public.cards(id,word,forbidden,category) values (279,'BIATHLON',array['ski','carabine','cible','neige','endurance'],'Sport');
insert into public.cards(id,word,forbidden,category) values (280,'HOCKEY',array['crosse','palet','glace','patins','équipe'],'Sport');
insert into public.cards(id,word,forbidden,category) values (281,'BASEBALL',array['batte','gant','Amérique','lancer','casquette'],'Sport');
insert into public.cards(id,word,forbidden,category) values (282,'CRICKET',array['Angleterre','batte','guichet','Inde','manche'],'Sport');
insert into public.cards(id,word,forbidden,category) values (283,'PÉTANQUE',array['boules','cochonnet','Provence','pastis','terrain'],'Sport');
insert into public.cards(id,word,forbidden,category) values (284,'BOWLING',array['quilles','boule','piste','strike','chaussures'],'Sport');
insert into public.cards(id,word,forbidden,category) values (285,'SKATE',array['planche','roulettes','rampe','figures','ville'],'Sport');
insert into public.cards(id,word,forbidden,category) values (286,'TRAMPOLINE',array['rebondir','sauter','toile','jardin','ressorts'],'Sport');
insert into public.cards(id,word,forbidden,category) values (287,'PARACHUTE',array['sauter','avion','ciel','ouvrir','atterrir'],'Sport');
insert into public.cards(id,word,forbidden,category) values (288,'ESCRIME',array['épée','masque','touche','fleuret','piste'],'Sport');
insert into public.cards(id,word,forbidden,category) values (289,'TAEKWONDO',array['Corée','pied','ceinture','coup','combat'],'Sport');
insert into public.cards(id,word,forbidden,category) values (290,'TRIATHLON',array['trois','nager','courir','pédaler','endurance'],'Sport');
insert into public.cards(id,word,forbidden,category) values (291,'MÉDAILLE',array['podium','cou','victoire','ruban','bronze'],'Sport');
insert into public.cards(id,word,forbidden,category) values (292,'STADE',array['gradins','pelouse','supporters','match','tribune'],'Sport');
insert into public.cards(id,word,forbidden,category) values (293,'ENTRAÎNEUR',array['équipe','consignes','banc','tactique','sifflet'],'Sport');
insert into public.cards(id,word,forbidden,category) values (294,'SUPPORTER',array['tribune','drapeau','chanter','équipe','maillot'],'Sport');
insert into public.cards(id,word,forbidden,category) values (295,'VESTIAIRE',array['casiers','douche','équipe','banc','sueur'],'Sport');
insert into public.cards(id,word,forbidden,category) values (296,'ÉBÉNISTE',array['bois','meuble','atelier','menuisier','artisan'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (297,'INFIRMIÈRE',array['piqûre','hôpital','soins','blouse','garde'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (298,'CHIRURGIEN',array['bloc','scalpel','opérer','gants','masque'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (299,'PHARMACIEN',array['médicaments','croix','officine','ordonnance','conseil'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (300,'PROFESSEUR',array['élèves','tableau','cours','notes','classe'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (301,'GÉOMÈTRE',array['terrain','mesure','bornage','plan','cadastre'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (302,'JUGE',array['tribunal','marteau','verdict','robe','sentence'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (303,'FACTEUR',array['courrier','sacoche','tournée','boîte','vélo'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (304,'BOUCHER',array['viande','couteau','étal','hachoir','tablier'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (305,'PÂTISSIER',array['gâteaux','crème','four','vitrine','sucre'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (306,'CUISINIER',array['toque','casseroles','restaurant','recette','fourneaux'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (307,'AGRICULTEUR',array['champs','tracteur','récolte','ferme','terre'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (308,'PÊCHEUR',array['filet','bateau','poissons','port','canne'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (309,'MAÇON',array['briques','ciment','mur','truelle','chantier'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (310,'PLOMBIER',array['tuyaux','fuite','robinet','clé','évier'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (311,'ÉLECTRICIEN',array['câbles','courant','prise','tableau','disjoncteur'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (312,'PEINTRE',array['pinceau','mur','rouleau','couleurs','bâche'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (313,'MENUISIER',array['bois','scie','planches','atelier','rabot'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (314,'MÉCANICIEN',array['moteur','garage','huile','clé','panne'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (315,'CHAUFFEUR',array['volant','route','passagers','permis','véhicule'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (316,'CAISSIÈRE',array['magasin','ticket','scanner','monnaie','file'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (317,'VENDEUR',array['magasin','client','conseil','rayon','caisse'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (318,'BANQUIER',array['argent','compte','prêt','guichet','costume'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (319,'COMPTABLE',array['chiffres','bilan','factures','tableur','impôts'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (320,'SECRÉTAIRE',array['agenda','téléphone','bureau','courrier','rendez-vous'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (321,'INGÉNIEUR',array['plans','calculs','technique','projet','diplôme'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (322,'INFORMATICIEN',array['code','bugs','écran','serveur','clavier'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (323,'PHOTOGRAPHE',array['objectif','flash','studio','cliché','pose'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (324,'ACTEUR',array['rôle','scène','réplique','tournage','casting'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (325,'DANSEUR',array['scène','chorégraphie','souplesse','pointes','spectacle'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (326,'MUSICIEN',array['instrument','partition','notes','concert','répétition'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (327,'ÉCRIVAIN',array['roman','pages','éditeur','plume','imagination'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (328,'BIBLIOTHÉCAIRE',array['livres','silence','rayonnages','prêt','fiches'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (329,'MARIN',array['bateau','mer','port','équipage','houle'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (330,'MILITAIRE',array['uniforme','caserne','ordre','treillis','grade'],'Métiers');
insert into public.cards(id,word,forbidden,category) values (331,'FORÊT',array['arbres','champignons','sentier','feuilles','sombre'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (332,'RIVIÈRE',array['courant','berge','pont','poissons','couler'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (333,'LAC',array['étendue','calme','barque','rive','baignade'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (334,'OCÉAN',array['vagues','immense','salé','profond','bateaux'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (335,'ÎLE',array['entourée','sable','Robinson','cocotiers','naufragé'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (336,'GROTTE',array['sombre','stalactites','humide','spéléo','préhistoire'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (337,'CASCADE',array['chute','bruit','rochers','torrent','mousse'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (338,'PRAIRIE',array['herbe','fleurs','vaches','verte','champ'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (339,'JARDIN',array['fleurs','pelouse','arroser','potager','clôture'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (340,'PARC',array['bancs','arbres','promenade','enfants','ville'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (341,'MUSÉE',array['tableaux','visite','silence','gardien','collection'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (342,'THÉÂTRE',array['scène','rideau','pièce','acteurs','fauteuils'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (343,'ÉGLISE',array['cloches','prière','vitraux','banc','curé'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (344,'MOSQUÉE',array['minaret','prière','tapis','coupole','appel'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (345,'MARCHÉ',array['étals','légumes','matin','panier','primeur'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (346,'BOULANGERIE',array['pain','odeur','matin','vitrine','file'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (347,'PHARMACIE',array['croix','verte','médicaments','comptoir','garde'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (348,'AMPHITHÉÂTRE',array['gradins','cours','arène','étudiants','Rome'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (349,'BANQUE',array['coffre','guichet','argent','distributeur','conseiller'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (350,'POSTE',array['colis','guichet','timbres','courrier','file'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (351,'GARE',array['quais','trains','horaires','valises','annonces'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (352,'MÉTRO',array['souterrain','rames','ticket','station','foule'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (353,'PONT',array['traverser','rivière','arches','piliers','relier'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (354,'TUNNEL',array['sombre','traverser','montagne','long','voûte'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (355,'PRISON',array['barreaux','cellule','gardien','peine','évasion'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (356,'CASERNE',array['pompiers','camion','alerte','uniforme','dortoir'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (357,'USINE',array['cheminée','production','ouvriers','machines','chaîne'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (358,'CHANTIER',array['grue','casque','briques','poussière','travaux'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (359,'FERME',array['animaux','grange','tracteur','campagne','foin'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (360,'ZOO',array['cages','animaux','visiteurs','enclos','soigneur'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (361,'CIRQUE',array['chapiteau','clown','piste','acrobates','trapèze'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (362,'BELVÉDÈRE',array['panorama','en hauteur','observer','balcon','paysage'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (363,'CAMPAGNE',array['champs','calme','village','nature','tracteur'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (364,'VILLAGE',array['clocher','petit','place','habitants','rural'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (365,'PÉPINIÈRE',array['plantes','arbres','jardinage','jeunes pousses','cultiver'],'Lieux');
insert into public.cards(id,word,forbidden,category) values (366,'ÉCLAIRCIE',array['nuages','soleil','pluie','ciel','météo'],'Général');
insert into public.cards(id,word,forbidden,category) values (367,'QUIPROQUO',array['malentendu','confusion','méprise','comédie','erreur'],'Général');
insert into public.cards(id,word,forbidden,category) values (368,'MÉTAPHORE',array['image','comparaison','formule','sens figuré','analogie'],'Général');
insert into public.cards(id,word,forbidden,category) values (369,'NUAGE',array['ciel','blanc','gris','flotter','orage'],'Général');
insert into public.cards(id,word,forbidden,category) values (370,'CLAPOTIS',array['bruit','eau','vagues','lac','remous'],'Général');
insert into public.cards(id,word,forbidden,category) values (371,'VENT',array['souffler','feuilles','rafale','moulin','invisible'],'Général');
insert into public.cards(id,word,forbidden,category) values (372,'BROUILLARD',array['épais','visibilité','matin','gris','phares'],'Général');
insert into public.cards(id,word,forbidden,category) values (373,'FEU',array['flammes','chaud','brûler','cheminée','fumée'],'Général');
insert into public.cards(id,word,forbidden,category) values (374,'FUMÉE',array['grise','cheminée','monter','tousser','signal'],'Général');
insert into public.cards(id,word,forbidden,category) values (375,'OMBRE',array['soleil','suivre','noire','portée','fraîche'],'Général');
insert into public.cards(id,word,forbidden,category) values (376,'SILENCE',array['calme','bruit','bibliothèque','chut','gêné'],'Général');
insert into public.cards(id,word,forbidden,category) values (377,'PEUR',array['trembler','noir','cri','frisson','monstre'],'Général');
insert into public.cards(id,word,forbidden,category) values (378,'RIRE',array['blague','joie','éclat','contagieux','larmes'],'Général');
insert into public.cards(id,word,forbidden,category) values (379,'LARME',array['pleurer','joue','tristesse','salée','mouchoir'],'Général');
insert into public.cards(id,word,forbidden,category) values (380,'BISOU',array['joue','lèvres','tendresse','claquer','affection'],'Général');
insert into public.cards(id,word,forbidden,category) values (381,'SECRET',array['chuchoter','garder','révéler','confidence','cachette'],'Général');
insert into public.cards(id,word,forbidden,category) values (382,'MENSONGE',array['vérité','nez','inventer','Pinocchio','tromper'],'Général');
insert into public.cards(id,word,forbidden,category) values (383,'SURPRISE',array['cadeau','inattendu','crier','fête','cacher'],'Général');
insert into public.cards(id,word,forbidden,category) values (384,'CHANCE',array['trèfle','hasard','gagner','porte-bonheur','coup'],'Général');
insert into public.cards(id,word,forbidden,category) values (385,'ARGENT',array['billets','pièces','banque','dépenser','riche'],'Général');
insert into public.cards(id,word,forbidden,category) values (386,'CADEAU',array['paquet','ruban','offrir','surprise','déballer'],'Général');
insert into public.cards(id,word,forbidden,category) values (387,'FÊTE',array['musique','danser','invités','ballons','ambiance'],'Général');
insert into public.cards(id,word,forbidden,category) values (388,'AMOUR',array['cœur','couple','Cupidon','passion','sentiment'],'Général');
insert into public.cards(id,word,forbidden,category) values (389,'AMITIÉ',array['copain','confiance','partager','fidèle','lien'],'Général');
insert into public.cards(id,word,forbidden,category) values (390,'FAMILLE',array['parents','enfants','repas','arbre','cousins'],'Général');
insert into public.cards(id,word,forbidden,category) values (391,'VOISIN',array['porte','immeuble','bruit','bonjour','palier'],'Général');
insert into public.cards(id,word,forbidden,category) values (392,'DIMANCHE',array['repos','grasse matinée','famille','église','marché'],'Général');
insert into public.cards(id,word,forbidden,category) values (393,'HIVER',array['froid','manteau','gel','saison','court'],'Général');
insert into public.cards(id,word,forbidden,category) values (394,'ÉTÉ',array['chaleur','maillot','soleil','juillet','saison'],'Général');
insert into public.cards(id,word,forbidden,category) values (395,'PRINTEMPS',array['fleurs','bourgeons','mars','renouveau','allergies'],'Général');
insert into public.cards(id,word,forbidden,category) values (396,'AUTOMNE',array['feuilles','roux','vent','châtaignes','rentrée'],'Général');
insert into public.cards(id,word,forbidden,category) values (397,'NUIT',array['noir','dormir','étoiles','silence','lune'],'Général');
insert into public.cards(id,word,forbidden,category) values (398,'MATIN',array['réveil','café','aube','lever','frais'],'Général');
insert into public.cards(id,word,forbidden,category) values (399,'ROUTE',array['bitume','virages','panneaux','rouler','longue'],'Général');
insert into public.cards(id,word,forbidden,category) values (400,'POUBELLE',array['déchets','sac','odeur','trier','vider'],'Général');
insert into public.cards(id,word,forbidden,category) values (401,'MÉNAGE',array['aspirateur','poussière','ranger','corvée','propre'],'Général');
insert into public.cards(id,word,forbidden,category) values (402,'DÉMÉNAGEMENT',array['cartons','camion','porter','nouveau','fatigue'],'Général');
insert into public.cards(id,word,forbidden,category) values (403,'RETARD',array['montre','excuse','courir','énervé','train'],'Général');
insert into public.cards(id,word,forbidden,category) values (404,'EMBOUTEILLAGE',array['klaxon','voitures','attendre','énervé','autoroute'],'Général');
insert into public.cards(id,word,forbidden,category) values (405,'GRÈVE',array['manifestation','pancartes','train','syndicat','bloqué'],'Général');
insert into public.cards(id,word,forbidden,category) values (406,'TITANIC',array['bateau','iceberg','DiCaprio','naufrage','romance'],'Films');
insert into public.cards(id,word,forbidden,category) values (407,'BATMAN',array['Gotham','cape','Joker','milliardaire','justicier'],'Films');
insert into public.cards(id,word,forbidden,category) values (408,'PRÉQUELLE',array['avant','saga','origine','suite','chronologie'],'Films');
insert into public.cards(id,word,forbidden,category) values (409,'TARZAN',array['jungle','liane','singes','cri','torse'],'Films');
insert into public.cards(id,word,forbidden,category) values (410,'CENDRILLON',array['pantoufle','citrouille','minuit','marraine','bal'],'Films');
insert into public.cards(id,word,forbidden,category) values (411,'PINOCCHIO',array['nez','bois','marionnette','mensonge','Geppetto'],'Films');
insert into public.cards(id,word,forbidden,category) values (412,'ALADDIN',array['lampe','génie','tapis','vœux','Agrabah'],'Films');
insert into public.cards(id,word,forbidden,category) values (413,'SHREK',array['ogre','vert','marais','âne','princesse'],'Films');
insert into public.cards(id,word,forbidden,category) values (414,'NEMO',array['poisson','océan','perdu','clown','papa'],'Films');
insert into public.cards(id,word,forbidden,category) values (415,'DISNEY',array['château','princesses','souris','parc','dessins'],'Films');
insert into public.cards(id,word,forbidden,category) values (416,'HORREUR',array['peur','sang','cri','nuit','sursaut'],'Films');
insert into public.cards(id,word,forbidden,category) values (417,'COMÉDIE',array['rire','drôle','léger','gags','détente'],'Films');
insert into public.cards(id,word,forbidden,category) values (418,'THRILLER',array['suspense','tension','enquête','sombre','twist'],'Films');
insert into public.cards(id,word,forbidden,category) values (419,'WESTERN',array['cowboy','cheval','duel','saloon','désert'],'Films');
insert into public.cards(id,word,forbidden,category) values (420,'DOCUMENTAIRE',array['réel','narrateur','nature','informer','images'],'Films');
insert into public.cards(id,word,forbidden,category) values (421,'DOUBLURE',array['cascade','acteur','remplaçant','scène','voix'],'Films');
insert into public.cards(id,word,forbidden,category) values (422,'STUDIO',array['tournage','décor','caméras','plateau','Hollywood'],'Films');
insert into public.cards(id,word,forbidden,category) values (423,'CASCADEUR',array['risque','doublure','saut','explosion','sécurité'],'Films');
insert into public.cards(id,word,forbidden,category) values (424,'FIGURANT',array['arrière-plan','muet','foule','silhouette','contrat'],'Films');
insert into public.cards(id,word,forbidden,category) values (425,'COSTUME',array['habiller','époque','atelier','essayage','personnage'],'Films');
insert into public.cards(id,word,forbidden,category) values (426,'MAQUILLAGE',array['poudre','pinceau','teint','loge','transformer'],'Films');
insert into public.cards(id,word,forbidden,category) values (427,'PROJECTEUR',array['lumière','faisceau','éclairer','plateau','chaud'],'Films');
insert into public.cards(id,word,forbidden,category) values (428,'FIGURATION',array['arrière-plan','acteurs','foule','scène','silhouette'],'Films');
insert into public.cards(id,word,forbidden,category) values (429,'GÉNÉRIQUE',array['noms','fin','défiler','musique','équipe'],'Films');
insert into public.cards(id,word,forbidden,category) values (430,'SUITE',array['deuxième','saga','retour','personnages','décevante'],'Films');
insert into public.cards(id,word,forbidden,category) values (431,'AMÉLIE',array['Poulain','Montmartre','Audrey Tautou','fabuleux destin','café'],'Films');
insert into public.cards(id,word,forbidden,category) values (432,'CANNES',array['festival','palme','Croisette','marches','jury'],'Films');
insert into public.cards(id,word,forbidden,category) values (433,'NETFLIX',array['abonnement','séries','streaming','épisodes','binge'],'Films');
insert into public.cards(id,word,forbidden,category) values (434,'SÉRIE',array['épisodes','saison','cliffhanger','personnages','semaine'],'Films');
insert into public.cards(id,word,forbidden,category) values (435,'DOUBLAGE',array['voix','langue','studio','synchro','comédien'],'Films');
insert into public.cards(id,word,forbidden,category) values (436,'CYMBALE',array['métal','frapper','percussion','bruit','paire'],'Musique');
insert into public.cards(id,word,forbidden,category) values (437,'FLÛTE',array['souffler','trous','bois','aiguë','traversière'],'Musique');
insert into public.cards(id,word,forbidden,category) values (438,'SAXOPHONE',array['jazz','cuivre','anche','courbé','solo'],'Musique');
insert into public.cards(id,word,forbidden,category) values (439,'ACCORDÉON',array['soufflet','bal','musette','touches','plier'],'Musique');
insert into public.cards(id,word,forbidden,category) values (440,'HARPE',array['cordes','ange','pincer','grande','dorée'],'Musique');
insert into public.cards(id,word,forbidden,category) values (441,'BASSE',array['grave','cordes','rythme','quatre','ampli'],'Musique');
insert into public.cards(id,word,forbidden,category) values (442,'MICRO',array['voix','scène','amplifier','pied','larsen'],'Musique');
insert into public.cards(id,word,forbidden,category) values (443,'PARTITION',array['notes','portée','lire','papier','pupitre'],'Musique');
insert into public.cards(id,word,forbidden,category) values (444,'MÉLODIE',array['air','fredonner','douce','tête','retenir'],'Musique');
insert into public.cards(id,word,forbidden,category) values (445,'REFRAIN',array['répéter','chanter','couplet','accrocheur','tous'],'Musique');
insert into public.cards(id,word,forbidden,category) values (446,'COUPLET',array['strophe','texte','refrain','chanter','vers'],'Musique');
insert into public.cards(id,word,forbidden,category) values (447,'ALBUM',array['pochette','titres','sortie','studio','vinyle'],'Musique');
insert into public.cards(id,word,forbidden,category) values (448,'VINYLE',array['disque','platine','tourner','craquements','collection'],'Musique');
insert into public.cards(id,word,forbidden,category) values (449,'PLAYLIST',array['titres','ordre','Spotify','écouter','créer'],'Musique');
insert into public.cards(id,word,forbidden,category) values (450,'FESTIVAL',array['scène','foule','été','camping','programmation'],'Musique');
insert into public.cards(id,word,forbidden,category) values (451,'RYTHME',array['tempo','battre','pied','mesure','groove'],'Musique');
insert into public.cards(id,word,forbidden,category) values (452,'DANSE',array['bouger','piste','musique','pas','corps'],'Musique');
insert into public.cards(id,word,forbidden,category) values (453,'CHORALE',array['voix','ensemble','chef','harmonie','église'],'Musique');
insert into public.cards(id,word,forbidden,category) values (454,'OPÉRA',array['soprano','scène','italien','aria','Garnier'],'Musique');
insert into public.cards(id,word,forbidden,category) values (455,'JAZZ',array['improvisation','saxo','swing','club','contrebasse'],'Musique');
insert into public.cards(id,word,forbidden,category) values (456,'ROCK',array['guitare','batterie','cheveux','concert','rebelle'],'Musique');
insert into public.cards(id,word,forbidden,category) values (457,'REGGAE',array['Jamaïque','Marley','détente','rasta','riddim'],'Musique');
insert into public.cards(id,word,forbidden,category) values (458,'CLASSIQUE',array['Mozart','orchestre','ancien','partition','sérieux'],'Musique');
insert into public.cards(id,word,forbidden,category) values (459,'TECHNO',array['électronique','boîte','basses','synthé','répétitif'],'Musique');
insert into public.cards(id,word,forbidden,category) values (460,'DJ',array['platines','mixer','soirée','casque','enchaîner'],'Musique');
insert into public.cards(id,word,forbidden,category) values (461,'AMPLI',array['son','brancher','volume','guitare','larsen'],'Musique');
insert into public.cards(id,word,forbidden,category) values (462,'VOLUME',array['fort','bouton','monter','baisser','voisins'],'Musique');
insert into public.cards(id,word,forbidden,category) values (463,'SOLO',array['seul','virtuose','morceau','improvisation','applaudir'],'Musique');
insert into public.cards(id,word,forbidden,category) values (464,'TOURNÉE',array['villes','bus','dates','scène','fatigue'],'Musique');
insert into public.cards(id,word,forbidden,category) values (465,'FAN',array['idole','poster','crier','autographe','collection'],'Musique');
insert into public.cards(id,word,forbidden,category) values (466,'SMARTPHONE',array['poche','applis','tactile','appels','photos'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (467,'TABLETTE',array['tactile','écran','lire','plate','enfants'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (468,'APPLICATION',array['télécharger','icône','store','mobile','gratuite'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (469,'CODE',array['secret','chiffres','saisir','déverrouiller','oublié'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (470,'BUG',array['erreur','planter','insecte','corriger','développeur'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (471,'VIRUS',array['infecter','fichier','danger','propager','ordinateur'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (472,'HACKER',array['intrusion','capuche','réseau','faille','illégal'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (473,'CLOUD',array['nuage','stocker','distant','sauvegarde','accès'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (474,'FICHIER',array['dossier','enregistrer','nom','ouvrir','extension'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (475,'DOSSIER',array['ranger','fichiers','jaune','ouvrir','arborescence'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (476,'CÂBLE',array['brancher','prise','fil','USB','emmêlé'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (477,'CHARGEUR',array['prise','brancher','recharger','oublié','câble'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (478,'ENCEINTE',array['son','bluetooth','musique','volume','portable'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (479,'CAPTEUR',array['mesure','signal','détection','température','mouvement'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (480,'CAMÉRA',array['filmer','objectif','surveillance','trépied','enregistrer'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (481,'TÉLÉVISION',array['canapé','chaînes','télécommande','salon','regarder'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (482,'TÉLÉCOMMANDE',array['boutons','perdue','canapé','piles','zapper'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (483,'CONSOLE',array['jeux','manette','télé','PlayStation','salon'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (484,'PROJECTION',array['écran','image','cinéma','lumière','diapositive'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (485,'GPS',array['itinéraire','voix','satellite','perdu','recalcul'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (486,'MAIL',array['boîte','envoyer','arobase','spam','répondre'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (487,'SPAM',array['indésirable','publicité','boîte','supprimer','filtre'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (488,'GOOGLE',array['chercher','moteur','onglet','résultats','verbe'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (489,'ALIMENTATION',array['électricité','bloc','prise','courant','énergie'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (490,'SELFIE',array['bras','sourire','téléphone','perche','soi-même'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (491,'ÉMOJI',array['smiley','jaune','message','exprimer','clavier'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (492,'BLUETOOTH',array['sans fil','appairer','dent','connexion','casque'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (493,'USB',array['clé','brancher','port','données','sens'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (494,'PIXEL',array['image','carré','minuscule','définition','zoom'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (495,'ALGORITHME',array['calcul','recommandation','complexe','informatique','suite'],'Technologie');
insert into public.cards(id,word,forbidden,category) values (496,'DAMES',array['pions','noir','blanc','damier','souffler'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (497,'TAROT',array['cartes','atouts','excuse','quatre','donne'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (498,'BELOTE',array['cartes','atout','annonce','partenaire','plis'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (499,'POKER',array['bluff','jetons','mise','tapis','quinte'],'Jeux');
insert into public.cards(id,word,forbidden,category) values (500,'UNO',array['cartes','couleurs','crier','pioche','plus deux'],'Jeux');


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
