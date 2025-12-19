package br.com.bjj.models;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Objects;

@Entity
@Table(name = "aula")
@Getter
@Setter
public class Aula implements Serializable {

    @Id
    @Column(name = "id")
    private String id;

    @Column(name = "nome")
    private String nome;

    @Column(name = "descricao")
    private String descricao;

    @Column(name = "url_imagem_capa")
    private String urlImagemCapa;

    @Column(name = "url_video")
    private String urlVideo;

    @ManyToOne
    @JoinColumn(name = "id_modulo")
    private Modulo modulo;

    @Column(name = "duracao_em_segundos")
    private int duracaoEmSegundos;

    @Column(name = "ordem")
    private int ordem;

    @Column(name = "habilitado")
    private boolean habilitado;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        Aula aula = (Aula) o;
        return Objects.equals(id, aula.id) && Objects.equals(nome, aula.nome) && Objects.equals(descricao, aula.descricao) && Objects.equals(urlImagemCapa, aula.urlImagemCapa) && Objects.equals(urlVideo, aula.urlVideo) && Objects.equals(modulo, aula.modulo);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}