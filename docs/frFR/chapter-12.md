# 8. Dépannage

PAS DE PANIER
 Vérifier Activé, la visibilité et le verrouillage de position.  Utiliser la position de réinitialisation.  Mes affectations ont besoin d'une rencontre reconnue et d'affectations personnelles admissibles.  Utilisez Test 5/10/25 pour vérifier l'affichage.

AUCUNE MISE EN GARDE / AUCUNE DEMANDE
Cochez DBM-Core, versions addon correspondantes, contexte réel de raid/instance/encounter, autorité leader, synchronisation des politiques actuelles, exclusions, connaissances orthographiques, préparation et preuves cibles. Gray et ? ne sont pas prêts. L'affichage personnel n'envoie pas de demandes.

TARGET INNOVÉ
Des destinataires dynamiques apparaissent lorsque la rencontre fournit des preuves d'identification. D'ici là, l'affichage indique que la cible n'est pas encore connue et reste grise. Un destinataire identifié ou modifié pour la première fois pendant le combat reste vu seulement jusqu'à ce qu'il soit préparé après le combat; utilisez votre barre d'action pendant ce temps. L'ancien destinataire ne peut pas être jeté à travers cette rangée.

Faible FPS
 Une bonne moyenne FPS peut encore cacher de courts étals Lua/UI. MRC répartit le travail du panneau d'arrière-plan sur les tiques; les appels à échéance et les comptes à rebours conservent leurs mises à jour rapides. Les snapshots Combat ne copient que les champs d'assignation transmis; la preuve complète reste sur les tâches originales. Les rapports défensifs en attente répétés fusionnent dans un nouveau rapport par emplacement. /mrc perf commence une mesure locale optionnelle. Exécutez-le à nouveau après 30-60 secondes de raid pour arrêter et imprimer le nombre, le temps total et le maximum inclus de Lua pour les cadres, les événements de combat-log, les messages supplémentaires et les panneaux. Un nombre >=5ms marque les plus longs parcours du gestionnaire MRC. L'écart de cadre indique l'intervalle de trame du client entier (y compris les autres addons/rendering), séparément de MRC Lua time; le pic de file affiche l'arriéré de MRC sortant.  Ces compteurs n'identifient pas la latence du serveur/network. Il ne permet pas le profilage global de script, l'envoi de messages de raid ou l'enregistrement de données. Il est désactivé après login/reload.  Comparer la même rencontre/view avec configuration fermée et rapporter la sortie si le bégaiement reste.

Diagnostic / journal de tirage est pour enquêter sur les tirages réels. Il n'est pas nécessaire de créer ou de distribuer le plan de raid ordinaire. Exportez-le avec l'erreur, le patron, la taille du raid et les étapes de reproduction.
