# Note TP2 AHIA

## 5.2 découverte de l'outil 


### 1. Structure de base d'un programme Xenomai

``` cpp
RT_TASK task1;     
RT_TASK task2;
RT_TASK task3;
RT_MUTEX mutex_cmpt;
RT_SEM barrier;
```

- 'RT_TASK'  correspond à la déclaration d'une tâche en temps réel. 
- 'RT_MUTEX' correspond à la déclaration d'un mutex, qui est un mécanisme de synchronisation utilisé pour protéger l'accès à une ressource partagée entre plusieurs tâches.
- 'RT_SEM' correspond à la déclaration d'un sémaphore, qui est un autre mécanisme de synchronisation utilisé pour contrôler l'accès à une ressource partagée entre plusieurs tâches.


### 2. Création d'une tâche en temps réel

Pour créer une tache la commande est la suivante : 

``` cpp
    rt_task_create(&task1, "th1", 0, 10, 0)
```

Ensuite pour la créer on utilise la commande suivante : 

``` cpp
    rt_task_start(&task1, &loop_plusplus, 0)
```

note : On remarque que le code utilise des mécanisme de vérification d'erreur pour chacune des étape sensible.

La task3 numéro 3  n'affiche pas son nom car elle n'est jamais  lancée. Pour la lancer il faut ajouté le code suivant :

``` cpp
    if (err = rt_task_start(&task3, &print_cmpt, 0)) {
        cerr << "Error task start: " << strerror(-err) << endl << flush;
        exit(EXIT_FAILURE);
    }
```


### 3. AJout d'un sémaphore pour synchroniser les tâches


Le role de barrier est de synchroniser les tâches. Il permet de s'assurer que toutes les tâches atteignent un certain point d'exécution avant de continuer.

Actuellemnt les taches bloquent car le sémaphore est initialisé à 0. Pour cela plusieurs options sont possibles : 


- On peut initialiser le sémaphore à 3, ce qui permet aux trois tâches de passer le point de synchronisation sans blocage. 

``` cpp
     rt_sem_create(&barrier, "s_sync", 3, S_FIFO);
```


- On peut aussi utiliser la fonction 'rt_sem_broadcast' pour libérer toutes les tâches en attente sur le sémaphore. Cela permet de débloquer toutes les tâches en même tempss.

``` cpp
    rt_sem_broadcast(&barrier);
```

On va d'ailleurs utilisé cette option car le tp veut faire en sorte que les taches démarent en même temps.

### 4. Modification de la priorité des tâches

j'ai également du modifié la priorité de la tache 3 pour qu'elle soit plus prioritaire que la atche 1. En effet 

``` cpp
    rt_task_create(&task3, "th3", 0, 11, 0) // 10 -> 11
```

On garde la priorité des tache en mode rate monotonic, la période de la tache 3 est plus longue que celle de la tache 2 elle doit avoir une prioriét plus élever que la tache 2 de plus pour ne pas être bloquer par la boucle inifinie de la tache 1 elel doit avoir une priorité plus élevée que la tache 1.


Ce qui nous donne :  t1 = 10, t2 = 12, t3 = 11.   T2 < T3 < T1

``` cpp
    rt_task_create(&task1, "th1", 0, 10, 0)
    rt_task_create(&task2, "th2", 0, 12, 0)
    rt_task_create(&task3, "th3", 0, 11, 0) 
```




### 5. Modification de la période de la atche 2


Le mecanisme pour aovir uen tache périodique est : 

``` cpp
      rt_task_set_periodic(NULL, 0, 1000000000);
```

les périodes des taches sont les suivantes :

- tache 1 : rt_task_set_periodic(NULL, 0, 100000000);  ($10^8$ ns) = 100 millisecondes
- tache 2 : rt_task_set_periodic(NULL, 0, 1000000000); ($10^9$ ns) = 1 seconde


j'ai modifié la période de la tache 3 pour qu'elle dure 250 ms :

``` cpp
    rt_task_set_periodic(NULL, 0, 250000000); // 250 ms
```

### 6. 

La plage de valeur de la variable cmpt etait aléatoire cela était du au faite que les opérations n'était pas atomique. 


- **FIX 1**: Dans la task 1 avec la boucle infinie.

```cpp
    for(int i = 0; i < 10000000000; i++){
      rt_mutex_acquire(&mutex_cmpt, TM_INFINITE);
      cmpt ++;
      cmpt --;
      rt_mutex_release(&mutex_cmpt);
  }
```

- **FIX 2**: Dans la task 2.

```cpp
    if (test){
      test = 0;
      rt_mutex_acquire(&mutex_cmpt, TM_INFINITE);
      cmpt ++;
      rt_mutex_release(&mutex_cmpt);
    } else {
      test = 1;
      rt_mutex_acquire(&mutex_cmpt, TM_INFINITE);
      cmpt --;
      rt_mutex_release(&mutex_cmpt);
    }
```

- **FIX 3**: Dans la task 3 qui affiche

```cpp
    rt_mutex_acquire(&mutex_cmpt, TM_INFINITE);
    int cmpt_copy = cmpt;
    rt_mutex_release(&mutex_cmpt);

    cout << cmpt_copy << endl;
```


### 7/ BONUS 

On peux fix le problème do logo avec : 

```cpp

```


### 5.3 Mécanisme de synchronisation avec Xenomai

### 1. Mécanisme de synchronisation du Xenomai

D'après la documentation de Xenomai le mécanisme classique pour syncrhonisé les tâche est le sémpaphore.


```cpp
    rt_sem_create(&barrier, "s_sync", 0, S_FIFO);
```


### 2. Event flag group


Un Event Flag Group est un mécanisme de synchronisation basé sur un champ de bits (32 bits).

Contrairement à un sémaphore qui ne gère qu'un seul compteur global, chaque bit du masque représente un événement indépendant (0 = non survenu, 1 = survenu). Cela permet à une tâche d'attendre une combinaison précise d'événements.

### 3. Event flag group


Nous avons d'abord définis une variable globale pour l'event flag group, une constante pour le masque d'événement ainsi qu'une variable pour l'event flag group. Ensuite, nous avons créé l'event flag group avec la fonction 'rt_event_create'.: 

```cpp
    constexpr bool EVT_L_RECEIVED = 0b1; 
    RT_EVENT event;
    rt_event_create(&ev_sync, "ev_sync", 0, EV_FIFO);
```
Nous avons rajouté une boucle dans la tache 21 afin de bouclé le programme.
Lorsque le client appuis sur la touche 1, le serveur reçoit le message et signale l'événement correspondant à l'event flag group.

```cpp
if (client_message[0] == '1'){
    rt_event_signal(&ev_sync, EVT_L_RECEIVED);
}
```

Dans la tache 22 on s'occupe d'attendre l'événement correspondant à l'event flag group. Lorsque l'événement est reçu, la tâche affiche le logo du chat.

```cpp

void print_cat(void *arg){
    unsigned int mask_r;
    while(1){
        rt_event_wait(&ev_sync, EVT_L_RECEIVED, &mask_r, EV_ALL, TM_INFINITE);
        rt_event_clear(&ev_sync, EVT_L_RECEIVED, nullptr); 
        cout << "    |\\__/,|   (`\\ " << endl;
        cout << "  _.|o o  |_   ) )" << endl;
        cout << "-(((---(((--------" << endl << flush;
    } 
}
```


## 6 caractérisation de l'application 

| Ligne | Variable | Bloc de la chaîne (Fig. 3) | Opération mesurée |
|---|---|---|---|
| 1 | `statsCapture` | (1) Acquisition image | `cap >> inputImg` (lecture + décodage de la vidéo) |
| 2 | `statsMarkers` | (2) Localisation marqueurs | `detectMarkers` (ArUco) |
| 3 | `statsComputeTransform` | (3) Mise à jour matrice de transformation | `computeTransform` (`getPerspectiveTransform`) |
| 4 | `statsApplyTransform` | (4) Transformation de l'image | `warpPerspective` |
| 5 | `statsFindCenter` | (5) Localisation du disque | `findDiskCenter` (gris, seuil, dilatation, contours, barycentre) |

## Résultats (en ms)

**60fps3.mp4**

| Bloc | Moyenne | Min | Max | Échantillons |
|---|---|---|---|---|
| (1) Capture | 2,13 | 0,25 | 12,34 | 387 |
| (2) Marqueurs | 6,83 | 6,12 | 12,40 | 386 |
| (3) Matrice | 0,0063 | 0,0035 | 0,040 | 259 |
| (4) Transformation | 2,02 | 1,74 | 3,43 | 386 |
| (5) Disque | 1,70 | 1,56 | 2,75 | 386 |

**60fps5.mp4**

| Bloc | Moyenne | Min | Max | Échantillons |
|---|---|---|---|---|
| (1) Capture | 2,40 | 0,33 | 12,92 | 900 |
| (2) Marqueurs | 6,05 | 5,46 | 13,12 | 899 |
| (3) Matrice | 0,0062 | 0,0034 | 0,088 | 423 |
| (4) Transformation | 2,31 | 2,01 | 3,71 | 871 |
| (5) Disque | 1,46 | 1,28 | 2,84 | 871 |


Détail des sommes :
- **60fps3, moyennes** : 2,129 + 6,833 + 0,006 + 2,018 + 1,699 = 12,685 ms → 1000 / 12,685 ≈ 78,8 fps
- **60fps5, moyennes** : 2,397 + 6,052 + 0,006 + 2,312 + 1,455 = 12,222 ms → 1000 / 12,222 ≈ 81,8 fps
- **60fps3, max** : 12,340 + 12,401 + 0,040 + 3,432 + 2,753 = 30,967 ms → 1000 / 30,967 ≈ 32,3 fps
- **60fps5, max** : 12,920 + 13,118 + 0,088 + 3,705 + 2,835 = 32,667 ms → 1000 / 32,667 ≈ 30,6 fps


Oui en moyenne mon pc arrive a faire tourné le programme à 60 fps mais il y a des pics de latence qui font que l'on peut descendre à 30 fps. 