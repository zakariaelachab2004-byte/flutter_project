
let classifierPromise = null;

async function getClassifier() {
    if (!classifierPromise) {
        classifierPromise = (async () => {
            const { pipeline, env } = await import(
                'https://cdn.jsdelivr.net/npm/@huggingface/transformers@3.8.1'
            );

            env.allowLocalModels = false;

            return await pipeline(
                'zero-shot-image-classification',
                'Xenova/clip-vit-base-patch32',
                {
                    device: 'wasm',
                    dtype: 'q8'
                }
            );
        })().catch(error => {
            classifierPromise = null;
            throw error;
        });
    }

    return await classifierPromise;
}

window.classifyClothing = async function (imageData) {
    try {
        console.log('Chargement du modèle CLIP...');

        const classifier = await getClassifier();

       

const categories = {
    'a football jersey with short sleeves': 'Haut',
    'a cotton t-shirt': 'Haut',
    'a hooded pullover sweatshirt': 'Haut',
    'a hoodie with a large front kangaroo pocket': 'Haut',
    'a sports hoodie without a full-length zipper': 'Haut',
    'a crewneck sweatshirt': 'Haut',

    'a pair of sports shorts': 'Short',

    'a pair of long trousers': 'Pantalon',
    'a pair of tracksuit pants': 'Pantalon',

    'a full-zip sports jacket without a hood': 'Veste',
    'a quarter-zip football training top without a hood': 'Veste',

    'a knitted football supporter scarf': 'Accessoire',
    'a football supporter cap': 'Accessoire'
};



        console.log('Classification de l’image...');

        const results = await classifier(
            imageData,
            Object.keys(categories)
        );

        const best = results[0];

        const prediction = {
            category: categories[best.label],
            label: best.label,
            score: best.score
        };

        console.log('Résultat IA :', prediction);

        return JSON.stringify(prediction);

    } catch (error) {
        console.error('Erreur CLIP :', error);
        throw error;
    }
};
