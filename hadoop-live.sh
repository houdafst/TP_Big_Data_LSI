
#!/bin/bash

set -e

SESSION="hadoop-live"

NN="hadoop-namenode"
DN1="hadoop-datanode1"
DN2="hadoop-datanode2"

# Vérifier que les conteneurs existent et fonctionnent
for c in "$NN" "$DN1" "$DN2"; do
    if ! docker inspect -f '{{.State.Running}}' "$c" 2>/dev/null | grep -q true; then
        echo "Erreur : le conteneur $c n'est pas actif."
        exit 1
    fi
done

# Fermer une ancienne session si elle existe
tmux kill-session -t "$SESSION" 2>/dev/null || true

# Créer la session et le premier terminal
tmux new-session -d -s "$SESSION" -n "Hadoop"

# Récupérer le premier panneau
P0=$(tmux list-panes -t "$SESSION" -F '#{pane_id}' | head -1)

# Créer les autres panneaux
tmux split-window -h -t "$P0"
P1=$(tmux list-panes -t "$SESSION" -F '#{pane_id}' | tail -1)

tmux split-window -v -t "$P1"
P2=$(tmux list-panes -t "$SESSION" -F '#{pane_id}' | tail -1)

tmux split-window -v -t "$P2"
P3=$(tmux list-panes -t "$SESSION" -F '#{pane_id}' | tail -1)

# Organiser les quatre panneaux
tmux select-layout -t "$SESSION" tiled

# Afficher les logs en direct
tmux send-keys -t "$P0" "docker logs -f --tail=30 $NN" C-m
tmux send-keys -t "$P1" "docker logs -f --tail=30 $DN1" C-m
tmux send-keys -t "$P2" "docker logs -f --tail=30 $DN2" C-m

# Ouvrir un terminal interactif dans le NameNode
tmux send-keys -t "$P3" "docker exec -it $NN bash" C-m

# Donner un titre aux panneaux
tmux select-pane -t "$P0" -T "NAMENODE"
tmux select-pane -t "$P1" -T "DATANODE 1"
tmux select-pane -t "$P2" -T "DATANODE 2"
tmux select-pane -t "$P3" -T "CLIENT HDFS"

# Activer l'affichage des titres
tmux set-option -t "$SESSION" pane-border-status top

# Afficher la session
tmux attach-session -t "$SESSION"

