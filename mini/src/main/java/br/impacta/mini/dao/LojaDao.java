package br.impacta.mini.dao;

import br.impacta.mini.model.Departamento;
import br.impacta.mini.model.Loja;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** DAO = classe que fala com o banco. Aqui ficam todos os comandos SQL de Loja. */
public class LojaDao {

    /** Lista as lojas com cidade, estado e saldo do caixa. */
    public List<Loja> listar() throws SQLException {
        String sql = "SELECT l.idPK, l.nomeFantasia, l.cidadeIdFK, c.nome AS cidade, "
                   + "       c.estadoSiglaFK AS estado, ca.valor AS saldo "
                   + "FROM Loja l "
                   + "JOIN Cidade c ON c.idPK = l.cidadeIdFK "
                   + "JOIN CaixaAtual ca ON ca.idLojaPK = l.idPK "
                   + "ORDER BY l.idPK";
        List<Loja> lista = new ArrayList<>();
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Loja l = new Loja();
                l.setId(rs.getInt("idPK"));
                l.setNomeFantasia(rs.getString("nomeFantasia"));
                l.setCidadeId(rs.getInt("cidadeIdFK"));
                l.setCidade(rs.getString("cidade"));
                l.setEstado(rs.getString("estado"));
                l.setSaldo(rs.getDouble("saldo"));
                lista.add(l);
            }
        }
        return lista;
    }

    /** Cadastra uma loja nova (a trigger cria o caixa dela com saldo zero). */
    public void inserir(String nomeFantasia, int cidadeId) throws SQLException {
        String sql = "INSERT INTO Loja (nomeFantasia, cidadeIdFK) VALUES (?, ?)";
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nomeFantasia);
            ps.setInt(2, cidadeId);
            ps.executeUpdate();
        }
    }

    /** Cidades para o campo de selecao do formulario. Cada item: {id, "Cidade - UF"}. */
    public List<String[]> listarCidades() throws SQLException {
        String sql = "SELECT idPK, nome, estadoSiglaFK FROM Cidade ORDER BY nome";
        List<String[]> lista = new ArrayList<>();
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new String[] { rs.getString("idPK"),
                                         rs.getString("nome") + " - " + rs.getString("estadoSiglaFK") });
            }
        }
        return lista;
    }

    /** Departamentos que existem em uma loja. */
    public List<Departamento> listarDepartamentos(int lojaId) throws SQLException {
        String sql = "SELECT d.idPK, d.nome FROM Departamento d "
                   + "JOIN LojaDepartamento ld ON ld.idDptoFK = d.idPK "
                   + "WHERE ld.idLojaFK = ? ORDER BY d.nome";
        List<Departamento> lista = new ArrayList<>();
        try (Connection con = Conexao.abrir();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, lojaId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Departamento d = new Departamento();
                    d.setId(rs.getInt("idPK"));
                    d.setNome(rs.getString("nome"));
                    lista.add(d);
                }
            }
        }
        return lista;
    }
}
