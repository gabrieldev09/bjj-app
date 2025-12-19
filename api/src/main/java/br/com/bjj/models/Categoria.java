package br.com.bjj.models;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Objects;

@Entity
@Table(name = "categoria")
@Getter
@Setter
public class Categoria implements Serializable {

    public static final String ID_PASSAGENS = "c2aadeab-509c-4062-88f4-643fa6655499";
    public static final String ID_RASPAGENS = "e47314b6-c3af-4e81-9fb4-47a3ab4477d2";
    public static final String ID_FINALIZACOES = "0bdcf691-ad6a-485f-b4ff-97060045968b";

    @Id
    @Column(name = "id")
    private String id;

    @Column(name = "nome")
    private String nome;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        Categoria categoria = (Categoria) o;
        return Objects.equals(id, categoria.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}
