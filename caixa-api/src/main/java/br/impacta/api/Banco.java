package br.impacta.api;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Ajuda a rodar um SELECT e devolver o resultado como lista de "linhas".
 *  Cada linha e um Map (nome da coluna -> valor), facil de virar JSON. */
public class Banco {

    public static List<Map<String, Object>> consultar(String sql, Object... parametros) throws SQLException {
        List<Map<String, Object>> linhas = new ArrayList<>();
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < parametros.length; i++) {
                ps.setObject(i + 1, parametros[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData meta = rs.getMetaData();
                while (rs.next()) {
                    Map<String, Object> linha = new LinkedHashMap<>();
                    for (int c = 1; c <= meta.getColumnCount(); c++) {
                        Object valor = rs.getObject(c);
                        // numeros ficam numeros; datas e textos viram texto
                        if (valor != null && !(valor instanceof Number)) {
                            valor = valor.toString();
                        }
                        linha.put(meta.getColumnLabel(c), valor);
                    }
                    linhas.add(linha);
                }
            }
        }
        return linhas;
    }
}
