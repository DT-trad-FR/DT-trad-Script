#!/bin/bash
# Script Name: DT-posTrad.sh
# Description: Opérations GIT suivant une traduction locale
# Version: 3.2
# Author: Manuel PINTOR
# Date: 2026-12-06
# Licence: GNU GPL v3.0
# Environment: Bash 5.2+

set -e

bold=$(tput bold)
normal=$(tput sgr0)
red="\e[31m"
green="\e[32m"
blink="\e[5m"
incolor="\e[0m"

# test git command exists on system
[ ! -x "$(command -v git)" ] && echo -e "${bold}${rouge}git doit être installé sur cette machine !${normal}${incolor}" && exit 1

# scriptDir       : dossier dans lequel est ce script (et DT-posTrad.sh)
# dtTradFolder	  : nom du dossier local de traduction de darktable
# localBaseFolder : racine du dossier local de traduction de sarktable
scriptDir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
dtTradFolder="DT-trad-FR"

# Initialisation des variables paramétrables
source $scriptDir/DT-preTrad.sh

gitBranchPrefix="${gitBranch}"

# On se positionne sur le dépôt local
cd "$localBaseFolder/$dtTradFolder"

# Récupération de la banche git actuelle
currBranch="`git branch --merged | grep "* $gitBranchPrefix" | awk -F"* " '{ print $2 }' | xargs`"

# Si elle n'existe pas, il n'y a rien à pusher
# Sinon, on demande s'il faut l'envoyer
if [ -z $currBranch ];
then
    echo -e "${bold}${rouge}Aucune branche locale n'est identifiée !${normal}${incolor}"
    echo "Il n'y a rien à envoyer sur $dtTradFolder."
else
    echo
    read -e -p "OK pour envoyer la branche $currBranch sur github $dtTradFolder ? [o/$(echo -e $bold$red"N"$incolor$normal)] " -n 1 -r sendBranch ; echo    
    if [[ $sendBranch =~ ^[YyOo]$ ]]
    then
        git add .

#       Saisie du message de commit 
        read -p "Message de commit ? " -r messageCommit ; echo 
    	git commit -m "$messageCommit"

        git push upstream "$currBranch"

	echo
        read -p "La branche locale $currBranch doit-elle à présent être supprimée ? [o/[o/$(echo -e $bold$red"N"$incolor$normal)] " -n 1 -r delCurrBranch ; echo    
        if [[ $delCurrBranch =~ ^[YyOo]$ ]]
	then
		git switch master
		git branch -D "$currBranch"
	fi

        echo
        echo -e "${blink}! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! ! !${normal}"
	echo 
        echo -e "${bold}${green}${blink}À PRÉSENT, MERCI DE PRÉVENIR DE CE PUSH LES AUTRES TRADUCTEURS SUR LE GROUPE Signal !${incolor}${normal}"
	echo 
        echo "Cela leur permettra de ne pas perdre leurs éventuelles traductions des mêmes parties..."
        echo "par une PR un peu trop précoce."
    else

#	Demande s'il faut conserver la branche et si non la supprime
	echo -e "Si cette branche n'a pas d'utilité future, elle peut être supprimée, autrement il faut ${bold}répondre o à la question suivante${normal}."
	echo 
    	read -p "Cette branche locale $currBranch doit-elle être conservée ? [o/$(echo -e $bold$red"N"$incolor$normal)] " -n 1 -r keepBranch ; echo    
    	if [[ -z $keepBranch || $keepBranch =~ ^[Nn]$ ]]
	then
	    git switch master
	    git branch -D "$currBranch"
	fi
    fi
fi    

exit 0



