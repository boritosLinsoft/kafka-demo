#!/bin/bash

(oc login -u admin -p redhat https://api.ocp4-mng.example.com:6443;oc project source) > /dev/null


source ./config.env

echo " Démarrage du consommateur sur le cluster PRIMAIRE..."

echo " Consumer Group: $CONSUMER_GROUP"

echo " Bootstrap: $PRIMARY_BOOTSTRAP_SERVERS"

# Fichier pour tracker les offsets consommés

OFFSET_FILE="$OFFSETS_DIR/primary_offsets.txt"

# Consommation depuis tous les topics

topics=$(IFS=, ; echo "${PRIMARY_TOPICS[*]}")

echo " Consommation depuis: $topics"

# Créer le fichier de log

echo "=== DÉBUT CONSOMMATION PRIMAIRE $(date) ===" > "$OFFSET_FILE"

echo "${TOPICS[@]}"

# Consommer seulement 2 messages par topic pour la démo
for topic in "${TOPICS[@]}"; do
	echo ""
        echo " Consommation de 2 messages depuis $topic..."   
        kubectl exec -n source -i cluster-a-kafka-0  -- \
           /opt/kafka/bin/kafka-console-consumer.sh \
           --bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
           --topic "$topic" \
           --group "$CONSUMER_GROUP" \
           --max-messages 2 \
           --from-beginning \
           --timeout-ms 30000 2>&1 | \
        while IFS= read -r line; do
           if [[ -n "$line" && ! "$line" =~ "Processed a total of" ]]; then
               timestamp=$(date '+%Y-%m-%d %H:%M:%S')
               echo "[$timestamp] PRIMAIRE - $topic: $line"
               echo "[$timestamp] PRIMAIRE - $topic: $line" >> "$OFFSET_FILE"
           fi
        done 
        # Vérifier si des messages ont été consommés
        if [ $? -eq 0 ]; then
            echo "✅ Messages consommés depuis $topic"
        else
            echo "⚠️  Aucun message consommé depuis $topic (peut être normal si déjà consommé)"
        fi
done
echo "=== FIN CONSOMMATION PRIMAIRE $(date) ===" >> "$OFFSET_FILE"
echo "✅ Consommateur primaire terminé"
echo " Logs sauvegardés dans: $OFFSET_FILE"

