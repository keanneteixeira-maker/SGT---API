const validarTarefa = (req, res, next) => {
    const { titulo } = req.body ?? {};

    // Na inclusao, o titulo e obrigatorio.
    if (req.method === "POST" && titulo === undefined) {
        return res.status(400).json({
            erro: "O campo 'titulo' é obrigatório."
        });
    }

    // Na inclusao ou atualizacao, quando o titulo for informado,
    // ele deve ser uma string e nao pode estar vazio.
    if (titulo !== undefined) {
        if (typeof titulo !== "string" || titulo.trim() === "") {
            return res.status(400).json({
                erro: "O campo 'titulo' é obrigatório e deve ser um texto."
            });
        }
    }

    // Se a validacao passar, continua para a proxima funcao.
    next();
};

export default validarTarefa;