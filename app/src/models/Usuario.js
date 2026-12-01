import mongoose from 'mongoose';
import bcrypt from 'bcrypt';

const usuarioSchema = new mongoose.Schema({
    nome: {
        type: String,
        required: true,
        trim: true
    },
    email: {
        type: String,
        required: true,
        unique: true,
        index: true,
        lowercase: true,
        trim: true
    },
    senha: {
        type: String,
        required: true,
        select: false // Não retorna a senha em consultas
    }

});

// Gera o hash da senha antes de salvar o usuario.
usuarioSchema.pre('save', async function () {

    // Se a senha nao foi modificada, encerra o middleware
    // sem gerar um novo hash.
    if (!this.isModified('senha')) {
        return;
    }

    // Gera o hash da senha utilizando 10 salt rounds.
    this.senha = await bcrypt.hash(this.senha, 10);
});

const Usuario = mongoose.model('Usuario', usuarioSchema);
export default Usuario;
