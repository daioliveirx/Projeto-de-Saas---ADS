package br.impacta.mini.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/** Abre a conexao com o banco. Os dados vem de variaveis de ambiente
 *  (assim, para ir para a nuvem, so trocamos as variaveis e nao o codigo). */
public class Conexao {

    private static String pegar(String nome, String padrao) {
        String valor = System.getenv(nome);
        return (valor == null || valor.isEmpty()) ? padrao : valor;
    }

    public static Connection abrir() throws SQLException {
        String url = pegar("DB_URL",
                "jdbc:mysql://localhost:3306/caixa_erp?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Sao_Paulo");
        String usuario = pegar("DB_USER", "saas");
        String senha = pegar("DB_PASS", "saas123");
        try {
            // carrega o driver (por padrao o do MySQL)
            Class.forName(pegar("DB_DRIVER", "com.mysql.cj.jdbc.Driver"));
        } catch (ClassNotFoundException e) {
            throw new SQLException("Driver do MySQL nao encontrado", e);
        }
        return DriverManager.getConnection(url, usuario, senha);
    }
}
