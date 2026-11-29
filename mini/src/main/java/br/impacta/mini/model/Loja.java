package br.impacta.mini.model;

/** Uma loja (linha da tabela Loja) junto com a cidade, o estado e o saldo do caixa. */
public class Loja {
    private int id;
    private String nomeFantasia;
    private int cidadeId;
    private String cidade;
    private String estado;
    private double saldo;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getNomeFantasia() { return nomeFantasia; }
    public void setNomeFantasia(String nomeFantasia) { this.nomeFantasia = nomeFantasia; }
    public int getCidadeId() { return cidadeId; }
    public void setCidadeId(int cidadeId) { this.cidadeId = cidadeId; }
    public String getCidade() { return cidade; }
    public void setCidade(String cidade) { this.cidade = cidade; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }
    public double getSaldo() { return saldo; }
    public void setSaldo(double saldo) { this.saldo = saldo; }
}
