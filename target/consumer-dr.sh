#!/bin/bash

source ./config.env

echo " Démarrage du consommateur sur le cluster DR..."

echo " Consumer Group: $CONSUMER_GROUP"

echo " Bootstrap: $DR_BOOTSTRAP_SERVERS"

# Fichier pour tracker les offsets consommés

OFFSET_FILE="$OFFSETS_DIR/dr_offsets.txt"

# Consommation depuis tous les topics (répliqués)

oc login -u admin -p redhat https://api.ocp4.example.com:6443

topics=$(IFS=, ; echo "${TOPICS[*]}")

echo " Consommation depuis: $topics"

# Créer le fichier de log
echo "=== DÉBUT CONSOMMATION DR $(date) ===" > "$OFFSET_FILE"

# Consommer les messages restants (sans --from-beginning pour reprendre où on s'est arrêté)
for topic in "${TOPICS[@]}"; do
	echo ""
	echo " Consommation des messages restants depuis $topic..."

        kubectl exec -n target cluster-b-kafka-0 -- \
            /opt/kafka/bin/kafka-console-consumer.sh \
            --bootstrap-server $DR_BOOTSTRAP_SERVERS \
            --topic "$topic" \
            --group "$CONSUMER_GROUP" \
            --max-messages 3 \
            --timeout-ms 30000 2>&1 | \
        while IFS= read -r line; do
             if [[ -n "$line" && ! "$line" =~ "Processed a total of" ]]; then
	            timestamp=$(date '+%Y-%m-%d %H:%M:%S')
                    echo "[$timestamp] DR - $topic: $line"
                    echo "[$timestamp] DR - $topic: $line" >> "$OFFSET_FILE"
             fi
        done																	    
       if [ $? -eq 0 ]; then
           echo "✅ Messages consommés depuis $topic sur DR"
       else
           echo "⚠️  Aucun nouveau message consommé depuis $topic"
       fi
done
echo "=== FIN CONSOMMATION DR $(date) ===" >> "$OFFSET_FILE"
echo "✅ Consommateur DR terminé"
echo " Logs sauvegardés dans: $OFFSET_FILE"
