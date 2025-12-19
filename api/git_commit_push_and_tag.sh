#/bin/sh

if [ -z "$1" ]; then
    echo "O nome da TAG está vazio. Interrompendo o script."
    exit 1  # Sair com um código de erro, como 1
fi

if [ -z "$2" ]; then
    echo "A mensagem de commit está vazia. Interrompendo o script."
    exit 1  # Sair com um código de erro, como 1
fi

git add *
git commit -m "$2"
git push origin main
git tag -a "$1" -m "$2"
git push origin "$1"