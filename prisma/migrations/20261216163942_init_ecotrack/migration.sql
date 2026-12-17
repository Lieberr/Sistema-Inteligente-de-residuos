-- CreateEnum
CREATE TYPE "StatusEmpresa" AS ENUM ('PENDENTE', 'ATIVA', 'SUSPENSA', 'INATIVA');

-- CreateEnum
CREATE TYPE "StatusUsuario" AS ENUM ('ATIVO', 'INATIVO', 'BLOQUEADO');

-- CreateEnum
CREATE TYPE "StatusAdmin" AS ENUM ('ATIVO', 'INATIVO', 'BLOQUEADO');

-- CreateEnum
CREATE TYPE "StatusVinculo" AS ENUM ('ATIVO', 'INATIVO');

-- CreateEnum
CREATE TYPE "PerfilEmpresa" AS ENUM ('GESTOR', 'OPERADOR', 'CONSULTA');

-- CreateEnum
CREATE TYPE "PerfilConvite" AS ENUM ('OPERADOR', 'CONSULTA');

-- CreateEnum
CREATE TYPE "StatusConvite" AS ENUM ('PENDENTE', 'ACEITO', 'EXPIRADO', 'CANCELADO');

-- CreateEnum
CREATE TYPE "StatusSolicitacaoEmpresa" AS ENUM ('PENDENTE', 'EM_ANALISE', 'APROVADA', 'REJEITADA');

-- CreateEnum
CREATE TYPE "StatusCadastro" AS ENUM ('ATIVO', 'INATIVO');

-- CreateEnum
CREATE TYPE "StatusColeta" AS ENUM ('PLANEJADA', 'EM_ANDAMENTO', 'CONCLUIDA', 'CANCELADA');

-- CreateEnum
CREATE TYPE "TipoResiduo" AS ENUM ('RECICLAVEL', 'ORGANICO', 'REJEITO', 'PERIGOSO', 'ELETRONICO', 'OUTRO');

-- CreateEnum
CREATE TYPE "StatusRegistroResiduo" AS ENUM ('REGISTRADO', 'VALIDADO', 'CANCELADO');

-- CreateEnum
CREATE TYPE "MetodoDestinacao" AS ENUM ('RECICLAGEM', 'COMPOSTAGEM', 'ATERRO', 'COPROCESSAMENTO', 'INCINERACAO', 'REUTILIZACAO', 'OUTRO');

-- CreateEnum
CREATE TYPE "StatusDestinacao" AS ENUM ('RASCUNHO', 'PROGRAMADA', 'EM_TRANSITO', 'CONCLUIDA', 'CANCELADA');

-- CreateEnum
CREATE TYPE "CategoriaOcorrencia" AS ENUM ('ATRASO_COLETA', 'DIVERGENCIA_PESO', 'DOCUMENTO_AUSENTE', 'PROBLEMA_FROTA', 'SEGURANCA', 'OUTRO');

-- CreateEnum
CREATE TYPE "PrioridadeOcorrencia" AS ENUM ('BAIXA', 'MEDIA', 'ALTA', 'CRITICA');

-- CreateEnum
CREATE TYPE "StatusOcorrencia" AS ENUM ('ABERTA', 'EM_ANDAMENTO', 'RESOLVIDA', 'CANCELADA');

-- CreateEnum
CREATE TYPE "TipoArquivo" AS ENUM ('COMPROVANTE_DESTINACAO', 'TICKET_PESAGEM', 'MANIFESTO_RESIDUOS', 'FOTO', 'OUTRO');

-- CreateEnum
CREATE TYPE "TipoCustoOperacional" AS ENUM ('COMBUSTIVEL', 'MANUTENCAO', 'PESSOAL', 'TRANSPORTE', 'DESTINACAO', 'EQUIPAMENTO', 'OUTRO');

-- CreateEnum
CREATE TYPE "TipoAtorAuditoria" AS ENUM ('MEMBRO_EMPRESA', 'ADMIN_PLATAFORMA', 'SISTEMA');

-- CreateTable
CREATE TABLE "empresas" (
    "id" UUID NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "razao_social" VARCHAR(200),
    "cnpj" VARCHAR(14),
    "status" "StatusEmpresa" NOT NULL DEFAULT 'PENDENTE',
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "empresas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "usuarios" (
    "id" UUID NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "email" VARCHAR(254) NOT NULL,
    "senha_hash" VARCHAR(255) NOT NULL,
    "status" "StatusUsuario" NOT NULL DEFAULT 'ATIVO',
    "email_verificado_em" TIMESTAMPTZ(6),
    "ultimo_acesso_em" TIMESTAMPTZ(6),
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "usuarios_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "admins_plataforma" (
    "id" UUID NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "email" VARCHAR(254) NOT NULL,
    "senha_hash" VARCHAR(255) NOT NULL,
    "status" "StatusAdmin" NOT NULL DEFAULT 'ATIVO',
    "ultimo_acesso_em" TIMESTAMPTZ(6),
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "admins_plataforma_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "solicitacoes_empresa" (
    "id" UUID NOT NULL,
    "nome_empresa" VARCHAR(160) NOT NULL,
    "razao_social" VARCHAR(200),
    "cnpj" VARCHAR(14),
    "nome_responsavel" VARCHAR(160) NOT NULL,
    "email_responsavel" VARCHAR(254) NOT NULL,
    "telefone" VARCHAR(30),
    "mensagem" TEXT,
    "status" "StatusSolicitacaoEmpresa" NOT NULL DEFAULT 'PENDENTE',
    "analisada_por_admin_id" UUID,
    "empresa_criada_id" UUID,
    "analisada_em" TIMESTAMPTZ(6),
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizada_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "solicitacoes_empresa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "unidades_operacionais" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "codigo" VARCHAR(40) NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "regiao" VARCHAR(120),
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "unidades_operacionais_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "membros_empresa" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "usuario_id" UUID NOT NULL,
    "unidade_id" UUID,
    "perfil" "PerfilEmpresa" NOT NULL DEFAULT 'OPERADOR',
    "status" "StatusVinculo" NOT NULL DEFAULT 'ATIVO',
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "membros_empresa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "convites_empresa" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "unidade_id" UUID,
    "convidado_por_membro_id" UUID NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "email" VARCHAR(254) NOT NULL,
    "cargo" VARCHAR(120) NOT NULL,
    "perfil" "PerfilConvite" NOT NULL,
    "token_hash" VARCHAR(255) NOT NULL,
    "status" "StatusConvite" NOT NULL DEFAULT 'PENDENTE',
    "expira_em" TIMESTAMPTZ(6) NOT NULL,
    "aceito_em" TIMESTAMPTZ(6),
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "convites_empresa_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rotas" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "unidade_id" UUID NOT NULL,
    "nome" VARCHAR(120) NOT NULL,
    "regiao" VARCHAR(120) NOT NULL,
    "distancia_km" DECIMAL(10,2),
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rotas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "veiculos" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "codigo" VARCHAR(40) NOT NULL,
    "placa" VARCHAR(10),
    "tipo" VARCHAR(80) NOT NULL,
    "capacidade_kg" DECIMAL(12,3),
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "veiculos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "equipes" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "unidade_id" UUID NOT NULL,
    "nome" VARCHAR(120) NOT NULL,
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "equipes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "coletas" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "unidade_id" UUID NOT NULL,
    "rota_id" UUID,
    "equipe_id" UUID,
    "veiculo_id" UUID,
    "criada_por_membro_id" UUID,
    "codigo" VARCHAR(50) NOT NULL,
    "prevista_em" TIMESTAMPTZ(6) NOT NULL,
    "iniciada_em" TIMESTAMPTZ(6),
    "concluida_em" TIMESTAMPTZ(6),
    "status" "StatusColeta" NOT NULL DEFAULT 'PLANEJADA',
    "observacoes" TEXT,
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizada_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "coletas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categorias_residuo" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "codigo" VARCHAR(40) NOT NULL,
    "nome" VARCHAR(120) NOT NULL,
    "tipo" "TipoResiduo" NOT NULL,
    "criterio" VARCHAR(200),
    "descricao" TEXT,
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "categorias_residuo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "registros_residuo" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "coleta_id" UUID,
    "unidade_origem_id" UUID NOT NULL,
    "categoria_id" UUID NOT NULL,
    "registrado_por_membro_id" UUID,
    "codigo" VARCHAR(50) NOT NULL,
    "peso_liquido_kg" DECIMAL(12,3) NOT NULL,
    "peso_bruto_kg" DECIMAL(12,3),
    "tara_kg" DECIMAL(12,3),
    "registrado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" "StatusRegistroResiduo" NOT NULL DEFAULT 'REGISTRADO',
    "observacoes" TEXT,
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "registros_residuo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transportadores" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "cnpj" VARCHAR(14),
    "telefone" VARCHAR(30),
    "tipo_transporte" VARCHAR(100),
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "transportadores_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "destinatarios" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "nome" VARCHAR(160) NOT NULL,
    "cnpj" VARCHAR(14),
    "tipo" VARCHAR(100) NOT NULL,
    "localizacao" VARCHAR(255),
    "capacidade_mensal_kg" DECIMAL(12,3),
    "status" "StatusCadastro" NOT NULL DEFAULT 'ATIVO',
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "destinatarios_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "destinacoes" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "transportador_id" UUID,
    "destinatario_id" UUID NOT NULL,
    "codigo" VARCHAR(50) NOT NULL,
    "metodo" "MetodoDestinacao" NOT NULL,
    "destinada_em" TIMESTAMPTZ(6),
    "status" "StatusDestinacao" NOT NULL DEFAULT 'RASCUNHO',
    "observacoes" TEXT,
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizada_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "destinacoes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "destinacao_itens" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "destinacao_id" UUID NOT NULL,
    "registro_residuo_id" UUID NOT NULL,
    "peso_destinado_kg" DECIMAL(12,3) NOT NULL,
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "destinacao_itens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "arquivos" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "destinacao_id" UUID,
    "enviado_por_membro_id" UUID,
    "nome" VARCHAR(255) NOT NULL,
    "chave_armazenamento" VARCHAR(500) NOT NULL,
    "tipo_mime" VARCHAR(150) NOT NULL,
    "tipo_arquivo" "TipoArquivo" NOT NULL DEFAULT 'OUTRO',
    "tamanho_bytes" BIGINT,
    "enviado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "arquivos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ocorrencias" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "unidade_id" UUID NOT NULL,
    "coleta_id" UUID,
    "responsavel_membro_id" UUID,
    "criada_por_membro_id" UUID,
    "protocolo" VARCHAR(50) NOT NULL,
    "titulo" VARCHAR(160) NOT NULL,
    "categoria" "CategoriaOcorrencia" NOT NULL,
    "prioridade" "PrioridadeOcorrencia" NOT NULL DEFAULT 'MEDIA',
    "descricao" TEXT NOT NULL,
    "aberta_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "prazo_em" TIMESTAMPTZ(6),
    "resolvida_em" TIMESTAMPTZ(6),
    "status" "StatusOcorrencia" NOT NULL DEFAULT 'ABERTA',
    "criada_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizada_em" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "ocorrencias_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "custos_operacionais" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "unidade_id" UUID NOT NULL,
    "competencia" DATE NOT NULL,
    "tipo" "TipoCustoOperacional" NOT NULL,
    "descricao" TEXT,
    "valor" DECIMAL(14,2) NOT NULL,
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "custos_operacionais_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auditorias" (
    "id" UUID NOT NULL,
    "empresa_id" UUID NOT NULL,
    "membro_empresa_id" UUID,
    "tipo_ator" "TipoAtorAuditoria" NOT NULL DEFAULT 'SISTEMA',
    "entidade" VARCHAR(100) NOT NULL,
    "entidade_id" VARCHAR(100) NOT NULL,
    "acao" VARCHAR(100) NOT NULL,
    "descricao" TEXT,
    "dados" JSONB,
    "criado_em" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "admin_plataforma_id" UUID,

    CONSTRAINT "auditorias_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "empresas_cnpj_key" ON "empresas"("cnpj");

-- CreateIndex
CREATE UNIQUE INDEX "usuarios_email_key" ON "usuarios"("email");

-- CreateIndex
CREATE UNIQUE INDEX "admins_plataforma_email_key" ON "admins_plataforma"("email");

-- CreateIndex
CREATE UNIQUE INDEX "solicitacoes_empresa_empresa_criada_id_key" ON "solicitacoes_empresa"("empresa_criada_id");

-- CreateIndex
CREATE INDEX "solicitacoes_empresa_status_criada_em_idx" ON "solicitacoes_empresa"("status", "criada_em");

-- CreateIndex
CREATE INDEX "solicitacoes_empresa_cnpj_idx" ON "solicitacoes_empresa"("cnpj");

-- CreateIndex
CREATE INDEX "unidades_operacionais_empresa_id_status_idx" ON "unidades_operacionais"("empresa_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "unidades_operacionais_empresa_id_id_key" ON "unidades_operacionais"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "unidades_operacionais_empresa_id_codigo_key" ON "unidades_operacionais"("empresa_id", "codigo");

-- CreateIndex
CREATE INDEX "membros_empresa_empresa_id_unidade_id_perfil_status_idx" ON "membros_empresa"("empresa_id", "unidade_id", "perfil", "status");

-- CreateIndex
CREATE UNIQUE INDEX "membros_empresa_empresa_id_id_key" ON "membros_empresa"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "membros_empresa_empresa_id_usuario_id_key" ON "membros_empresa"("empresa_id", "usuario_id");

-- CreateIndex
CREATE UNIQUE INDEX "convites_empresa_token_hash_key" ON "convites_empresa"("token_hash");

-- CreateIndex
CREATE INDEX "convites_empresa_empresa_id_status_expira_em_idx" ON "convites_empresa"("empresa_id", "status", "expira_em");

-- CreateIndex
CREATE INDEX "convites_empresa_empresa_id_email_idx" ON "convites_empresa"("empresa_id", "email");

-- CreateIndex
CREATE INDEX "rotas_empresa_id_status_idx" ON "rotas"("empresa_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "rotas_empresa_id_id_key" ON "rotas"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "rotas_empresa_id_unidade_id_id_key" ON "rotas"("empresa_id", "unidade_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "rotas_empresa_id_unidade_id_nome_key" ON "rotas"("empresa_id", "unidade_id", "nome");

-- CreateIndex
CREATE INDEX "veiculos_empresa_id_status_idx" ON "veiculos"("empresa_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "veiculos_empresa_id_id_key" ON "veiculos"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "veiculos_empresa_id_codigo_key" ON "veiculos"("empresa_id", "codigo");

-- CreateIndex
CREATE UNIQUE INDEX "veiculos_empresa_id_placa_key" ON "veiculos"("empresa_id", "placa");

-- CreateIndex
CREATE INDEX "equipes_empresa_id_status_idx" ON "equipes"("empresa_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "equipes_empresa_id_id_key" ON "equipes"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "equipes_empresa_id_unidade_id_id_key" ON "equipes"("empresa_id", "unidade_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "equipes_empresa_id_unidade_id_nome_key" ON "equipes"("empresa_id", "unidade_id", "nome");

-- CreateIndex
CREATE INDEX "coletas_empresa_id_unidade_id_prevista_em_idx" ON "coletas"("empresa_id", "unidade_id", "prevista_em");

-- CreateIndex
CREATE INDEX "coletas_empresa_id_status_idx" ON "coletas"("empresa_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "coletas_empresa_id_id_key" ON "coletas"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "coletas_empresa_id_unidade_id_id_key" ON "coletas"("empresa_id", "unidade_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "coletas_empresa_id_codigo_key" ON "coletas"("empresa_id", "codigo");

-- CreateIndex
CREATE INDEX "categorias_residuo_empresa_id_tipo_status_idx" ON "categorias_residuo"("empresa_id", "tipo", "status");

-- CreateIndex
CREATE UNIQUE INDEX "categorias_residuo_empresa_id_id_key" ON "categorias_residuo"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "categorias_residuo_empresa_id_codigo_key" ON "categorias_residuo"("empresa_id", "codigo");

-- CreateIndex
CREATE INDEX "registros_residuo_empresa_id_unidade_origem_id_registrado_e_idx" ON "registros_residuo"("empresa_id", "unidade_origem_id", "registrado_em");

-- CreateIndex
CREATE INDEX "registros_residuo_empresa_id_categoria_id_registrado_em_idx" ON "registros_residuo"("empresa_id", "categoria_id", "registrado_em");

-- CreateIndex
CREATE INDEX "registros_residuo_empresa_id_status_idx" ON "registros_residuo"("empresa_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "registros_residuo_empresa_id_id_key" ON "registros_residuo"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "registros_residuo_empresa_id_codigo_key" ON "registros_residuo"("empresa_id", "codigo");

-- CreateIndex
CREATE INDEX "transportadores_empresa_id_nome_idx" ON "transportadores"("empresa_id", "nome");

-- CreateIndex
CREATE UNIQUE INDEX "transportadores_empresa_id_id_key" ON "transportadores"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "transportadores_empresa_id_cnpj_key" ON "transportadores"("empresa_id", "cnpj");

-- CreateIndex
CREATE INDEX "destinatarios_empresa_id_nome_idx" ON "destinatarios"("empresa_id", "nome");

-- CreateIndex
CREATE UNIQUE INDEX "destinatarios_empresa_id_id_key" ON "destinatarios"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "destinatarios_empresa_id_cnpj_key" ON "destinatarios"("empresa_id", "cnpj");

-- CreateIndex
CREATE INDEX "destinacoes_empresa_id_status_destinada_em_idx" ON "destinacoes"("empresa_id", "status", "destinada_em");

-- CreateIndex
CREATE INDEX "destinacoes_empresa_id_destinatario_id_idx" ON "destinacoes"("empresa_id", "destinatario_id");

-- CreateIndex
CREATE UNIQUE INDEX "destinacoes_empresa_id_id_key" ON "destinacoes"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "destinacoes_empresa_id_codigo_key" ON "destinacoes"("empresa_id", "codigo");

-- CreateIndex
CREATE INDEX "destinacao_itens_empresa_id_registro_residuo_id_idx" ON "destinacao_itens"("empresa_id", "registro_residuo_id");

-- CreateIndex
CREATE UNIQUE INDEX "destinacao_itens_empresa_id_id_key" ON "destinacao_itens"("empresa_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "destinacao_itens_empresa_id_destinacao_id_registro_residuo__key" ON "destinacao_itens"("empresa_id", "destinacao_id", "registro_residuo_id");

-- CreateIndex
CREATE UNIQUE INDEX "arquivos_chave_armazenamento_key" ON "arquivos"("chave_armazenamento");

-- CreateIndex
CREATE INDEX "arquivos_empresa_id_destinacao_id_idx" ON "arquivos"("empresa_id", "destinacao_id");

-- CreateIndex
CREATE INDEX "arquivos_empresa_id_enviado_em_idx" ON "arquivos"("empresa_id", "enviado_em");

-- CreateIndex
CREATE UNIQUE INDEX "arquivos_empresa_id_id_key" ON "arquivos"("empresa_id", "id");

-- CreateIndex
CREATE INDEX "ocorrencias_empresa_id_status_prioridade_idx" ON "ocorrencias"("empresa_id", "status", "prioridade");

-- CreateIndex
CREATE INDEX "ocorrencias_empresa_id_unidade_id_aberta_em_idx" ON "ocorrencias"("empresa_id", "unidade_id", "aberta_em");

-- CreateIndex
CREATE UNIQUE INDEX "ocorrencias_empresa_id_protocolo_key" ON "ocorrencias"("empresa_id", "protocolo");

-- CreateIndex
CREATE INDEX "custos_operacionais_empresa_id_unidade_id_competencia_idx" ON "custos_operacionais"("empresa_id", "unidade_id", "competencia");

-- CreateIndex
CREATE INDEX "custos_operacionais_empresa_id_tipo_competencia_idx" ON "custos_operacionais"("empresa_id", "tipo", "competencia");

-- CreateIndex
CREATE INDEX "auditorias_empresa_id_entidade_entidade_id_idx" ON "auditorias"("empresa_id", "entidade", "entidade_id");

-- CreateIndex
CREATE INDEX "auditorias_empresa_id_criado_em_idx" ON "auditorias"("empresa_id", "criado_em");

-- AddForeignKey
ALTER TABLE "solicitacoes_empresa" ADD CONSTRAINT "solicitacoes_empresa_analisada_por_admin_id_fkey" FOREIGN KEY ("analisada_por_admin_id") REFERENCES "admins_plataforma"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "solicitacoes_empresa" ADD CONSTRAINT "solicitacoes_empresa_empresa_criada_id_fkey" FOREIGN KEY ("empresa_criada_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "unidades_operacionais" ADD CONSTRAINT "unidades_operacionais_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membros_empresa" ADD CONSTRAINT "membros_empresa_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membros_empresa" ADD CONSTRAINT "membros_empresa_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membros_empresa" ADD CONSTRAINT "membros_empresa_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "convites_empresa" ADD CONSTRAINT "convites_empresa_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "convites_empresa" ADD CONSTRAINT "convites_empresa_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "convites_empresa" ADD CONSTRAINT "convites_empresa_empresa_id_convidado_por_membro_id_fkey" FOREIGN KEY ("empresa_id", "convidado_por_membro_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rotas" ADD CONSTRAINT "rotas_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rotas" ADD CONSTRAINT "rotas_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "veiculos" ADD CONSTRAINT "veiculos_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "equipes" ADD CONSTRAINT "equipes_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "equipes" ADD CONSTRAINT "equipes_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "coletas" ADD CONSTRAINT "coletas_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "coletas" ADD CONSTRAINT "coletas_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "coletas" ADD CONSTRAINT "coletas_empresa_id_unidade_id_rota_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id", "rota_id") REFERENCES "rotas"("empresa_id", "unidade_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "coletas" ADD CONSTRAINT "coletas_empresa_id_unidade_id_equipe_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id", "equipe_id") REFERENCES "equipes"("empresa_id", "unidade_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "coletas" ADD CONSTRAINT "coletas_empresa_id_veiculo_id_fkey" FOREIGN KEY ("empresa_id", "veiculo_id") REFERENCES "veiculos"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "coletas" ADD CONSTRAINT "coletas_empresa_id_criada_por_membro_id_fkey" FOREIGN KEY ("empresa_id", "criada_por_membro_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "categorias_residuo" ADD CONSTRAINT "categorias_residuo_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registros_residuo" ADD CONSTRAINT "registros_residuo_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registros_residuo" ADD CONSTRAINT "registros_residuo_empresa_id_coleta_id_fkey" FOREIGN KEY ("empresa_id", "coleta_id") REFERENCES "coletas"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registros_residuo" ADD CONSTRAINT "registros_residuo_empresa_id_unidade_origem_id_fkey" FOREIGN KEY ("empresa_id", "unidade_origem_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registros_residuo" ADD CONSTRAINT "registros_residuo_empresa_id_categoria_id_fkey" FOREIGN KEY ("empresa_id", "categoria_id") REFERENCES "categorias_residuo"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "registros_residuo" ADD CONSTRAINT "registros_residuo_empresa_id_registrado_por_membro_id_fkey" FOREIGN KEY ("empresa_id", "registrado_por_membro_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transportadores" ADD CONSTRAINT "transportadores_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinatarios" ADD CONSTRAINT "destinatarios_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinacoes" ADD CONSTRAINT "destinacoes_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinacoes" ADD CONSTRAINT "destinacoes_empresa_id_transportador_id_fkey" FOREIGN KEY ("empresa_id", "transportador_id") REFERENCES "transportadores"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinacoes" ADD CONSTRAINT "destinacoes_empresa_id_destinatario_id_fkey" FOREIGN KEY ("empresa_id", "destinatario_id") REFERENCES "destinatarios"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinacao_itens" ADD CONSTRAINT "destinacao_itens_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinacao_itens" ADD CONSTRAINT "destinacao_itens_empresa_id_destinacao_id_fkey" FOREIGN KEY ("empresa_id", "destinacao_id") REFERENCES "destinacoes"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "destinacao_itens" ADD CONSTRAINT "destinacao_itens_empresa_id_registro_residuo_id_fkey" FOREIGN KEY ("empresa_id", "registro_residuo_id") REFERENCES "registros_residuo"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "arquivos" ADD CONSTRAINT "arquivos_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "arquivos" ADD CONSTRAINT "arquivos_empresa_id_destinacao_id_fkey" FOREIGN KEY ("empresa_id", "destinacao_id") REFERENCES "destinacoes"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "arquivos" ADD CONSTRAINT "arquivos_empresa_id_enviado_por_membro_id_fkey" FOREIGN KEY ("empresa_id", "enviado_por_membro_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ocorrencias" ADD CONSTRAINT "ocorrencias_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ocorrencias" ADD CONSTRAINT "ocorrencias_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ocorrencias" ADD CONSTRAINT "ocorrencias_empresa_id_unidade_id_coleta_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id", "coleta_id") REFERENCES "coletas"("empresa_id", "unidade_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ocorrencias" ADD CONSTRAINT "ocorrencias_empresa_id_responsavel_membro_id_fkey" FOREIGN KEY ("empresa_id", "responsavel_membro_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ocorrencias" ADD CONSTRAINT "ocorrencias_empresa_id_criada_por_membro_id_fkey" FOREIGN KEY ("empresa_id", "criada_por_membro_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "custos_operacionais" ADD CONSTRAINT "custos_operacionais_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "custos_operacionais" ADD CONSTRAINT "custos_operacionais_empresa_id_unidade_id_fkey" FOREIGN KEY ("empresa_id", "unidade_id") REFERENCES "unidades_operacionais"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auditorias" ADD CONSTRAINT "auditorias_empresa_id_fkey" FOREIGN KEY ("empresa_id") REFERENCES "empresas"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auditorias" ADD CONSTRAINT "auditorias_empresa_id_membro_empresa_id_fkey" FOREIGN KEY ("empresa_id", "membro_empresa_id") REFERENCES "membros_empresa"("empresa_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auditorias" ADD CONSTRAINT "auditorias_admin_plataforma_id_fkey" FOREIGN KEY ("admin_plataforma_id") REFERENCES "admins_plataforma"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
