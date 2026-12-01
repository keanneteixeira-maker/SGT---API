import mongoose from 'mongoose';

const tarefaSchema = new mongoose.Schema({
    titulo: {
        type: String,
        required: [true, "O campo título é obrigatório."],
        trim: true,
        minlength: [3, "O título deve ter no mínimo 3 caracteres."],
        maxlength: [50, "O título deve ter no máximo 50 caracteres."],
        validate: {
            validator: function (v) {
                // Não permite o título "Tarefa"
                return v.toLowerCase() !== "tarefa";
            },
            message: props => `${props.value} não é um título válido!`
        }
    },
    prioridade: {
        type: String,
        required: [true, "O campo prioridade é obrigatório."],
        enum: {
            values: ["Baixa", "Média", "Alta"],
            message: "A prioridade deve ser Baixa, Média ou Alta."
        }
    },
    concluida: {
        type: Boolean,
        default: false
    },
    usuario: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Usuario', // Referencia o Model 'Usuario'
        required: [true, "O campo usuário é obrigatório."]
    },
    anexo: { type: String }, // Campo para armazenar o caminho do anexo
    anexos: [{ type: String }] // Array de strings para múltiplos anexos

},
    // Adiciona createdAt e updatedAt automaticamente
    { timestamps: true });

const Tarefa = mongoose.model('Tarefa', tarefaSchema);
export default Tarefa;