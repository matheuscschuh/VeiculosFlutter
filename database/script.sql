CREATE TABLE IF NOT EXISTS marcas (
	codigo INTEGER PRIMARY KEY AUTOINCREMENT,
	nome TEXT NOT NULL UNIQUE CHECK (LENGTH(nome) <= 50 AND TRIM(nome) <> '')
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_marcas_nome
    ON marcas (LOWER(TRIM(nome)));

CREATE TABLE IF NOT EXISTS veiculos (
	codigo INTEGER PRIMARY KEY AUTOINCREMENT,
	placa TEXT NOT NULL UNIQUE CHECK (LENGTH(placa) <= 15 AND TRIM(placa) <> '' AND placa = UPPER(placa)),
   	modelo TEXT NOT NULL CHECK (LENGTH(modelo) <= 30 AND TRIM(modelo) <> ''),
	ano INT NOT NULL,
	codigo_marca INT NOT NULL,
	tipo TEXT NOT NULL CHECK (tipo IN ('Carro', 'Moto')),
	possui_ar_condicionado INTEGER CHECK (possui_ar_condicionado IN(0, 1)),
	possui_bau INTEGER CHECK (possui_bau IN(0, 1)),

	CONSTRAINT fk_marca
		FOREIGN KEY (codigo_marca) REFERENCES marcas(codigo) ON DELETE RESTRICT,

	CONSTRAINT ano_valido
        CHECK (ano >= 1950),


	CONSTRAINT verificacao_atributos_veiculo
		CHECK (
        (tipo = 'Carro' AND possui_ar_condicionado IS NOT NULL AND possui_bau IS NULL)
        OR
        (tipo = 'Moto' AND possui_bau IS NOT NULL AND possui_ar_condicionado IS NULL)
    )

);

CREATE TABLE IF NOT EXISTS logtransacao (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	tabela TEXT NOT NULL,
    operacao TEXT NOT NULL,
    data_hora TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);


CREATE TRIGGER IF NOT EXISTS validar_ano_insert
BEFORE INSERT ON veiculos
BEGIN
    SELECT CASE
        WHEN NEW.ano > CAST(strftime('%Y', 'now', 'localtime') AS INTEGER) THEN
            RAISE(ABORT, 'O ano não pode ser maior que o ano atual.')
    END;
END;

CREATE TRIGGER IF NOT EXISTS validar_ano_update
BEFORE UPDATE ON veiculos
BEGIN
    SELECT CASE
        WHEN NEW.ano > CAST(strftime('%Y', 'now', 'localtime') AS INTEGER) THEN
            RAISE(ABORT, 'Erro: O ano informado não pode ser maior que o ano atual.')
    END;
END;

CREATE TRIGGER IF NOT EXISTS log_veiculos_insert
AFTER INSERT ON veiculos
   BEGIN
	INSERT INTO logtransacao (tabela, operacao)
   	VALUES ('veiculos', 'INSERT');

END;

CREATE TRIGGER IF NOT EXISTS log_veiculos_update
AFTER UPDATE ON veiculos
   BEGIN
	INSERT INTO logtransacao (tabela, operacao)
   	VALUES ('veiculos', 'UPDATE');

END;


CREATE TRIGGER IF NOT EXISTS log_veiculos_delete
AFTER DELETE ON veiculos
   BEGIN
	INSERT INTO logtransacao (tabela, operacao)
   	VALUES ('veiculos', 'DELETE');

END;


