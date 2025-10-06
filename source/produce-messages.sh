#!/bin/bash

source ./config.env

echo " Production de $MESSAGES_PER_TOPIC messages par topic..."

for topic in "${PRIMARY_TOPICS[@]}"; do

    echo " Envoi messages vers topic: $topic"
    for ((i=1; i<=$MESSAGES_PER_TOPIC; i++)); do

	    message="Message-$i du $(date '+%Y-%m-%d %H:%M:%S') pour $topic"
		        
           # Production du message
           kubectl exec -n source -i cluster-a-kafka-0 -- \
		   /opt/kafka/bin/kafka-console-producer.sh \
		   --bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
		   --topic $topic <<< "$message" 
	   echo "✅ Message $i envoyé à $topic: $message"
	   sleep 1
   done
done

echo " Statistiques des messages produits..."
for topic in "${PRIMARY_TOPICS[@]}"; do

	count=$(kubectl exec -n source cluster-a-kafka-0 -- \
		/opt/kafka/bin/kafka-run-class.sh kafka.tools.GetOffsetShell \
		--bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
		--topic $topic \
		--time -1 | awk -F ":" '{sum += $3} END {print sum}')
        echo " Topic $topic: $count messages"
done
