# TP 3 Big Data — Hadoop, MapReduce et YARN

**FST-SBZ** · **A.U. 2026-2027** · **3ème LSI**

**Dr. -Ing. Houda BENALI**

## Objectif

Ce TP constitue une première initiation à l'utilisation de YARN pour exécuter une application MapReduce écrite en Java.

## Description

Au terme de ce TP, vous serez capables :

- de développer une chaîne de traitement Hadoop/MapReduce (un Mapper et un Reducer) en Java ;
- de déployer et d’exécuter votre chaîne de traitement MapReduce sur un conteneur Docker simulant un cluster Hadoop ;
- de ramener vos résultats d’analyse en local sur votre machine.

## Environnement logiciel

- Apache Hadoop version 3.5.0 sur Docker ;
- IDE : Eclipse ;
- JDK : 1.8.

---

# 1ère partie : Développer une chaîne de traitement Hadoop/MapReduce avec Java

## Objectif

Nous allons tester un programme MapReduce grâce à un exemple très simple, le **WordCount**, l’équivalent du HelloWorld pour les applications de traitement de données.

Le WordCount permet de calculer le nombre de mots dans un fichier donné, en décomposant le calcul en deux étapes :

- **Mapping** : découper le texte en mots et délivrer en sortie un flux textuel où chaque ligne contient le mot trouvé, suivi de la valeur `1` (pour indiquer que le mot a été trouvé une fois).
- **Reducing** : faire la somme des `1` pour chaque mot afin de trouver le nombre total d’occurrences de ce mot dans le texte.

## Étape 1 : Créer un projet Maven dans Eclipse

Commençons par créer un projet Maven dans Eclipse. Nous utiliserons dans notre cas JDK 1.8.

Définir les valeurs suivantes pour votre projet :

- **GroupId** : `hadoop.mapreduce`
- **ArtifactId** : `wordcount`
- **Version** : `1`

## Étape 2 : Ajouter les dépendances

Ajoutez les dépendances suivantes dans le fichier `pom.xml` :

```xml
<dependencies>
    <dependency>
        <groupId>org.apache.hadoop</groupId>
        <artifactId>hadoop-common</artifactId>
        <version>3.5.0</version>
    </dependency>

    <dependency>
        <groupId>org.apache.hadoop</groupId>
        <artifactId>hadoop-mapreduce-client-core</artifactId>
        <version>3.5.0</version>
    </dependency>

    <dependency>
        <groupId>org.apache.hadoop</groupId>
        <artifactId>hadoop-hdfs</artifactId>
        <version>3.5.0</version>
    </dependency>

    <dependency>
        <groupId>org.apache.hadoop</groupId>
        <artifactId>hadoop-mapreduce-client-common</artifactId>
        <version>3.5.0</version>
    </dependency>
</dependencies>
```

## Étape 3 : Créer le package

Ajoutez un package `tn.fst.sbz.tp3` sous le répertoire `src/main/java`.

## Étape 4 : Créer la classe `WordCountMapper.java`

Créez la classe `WordCountMapper.java` dans le package `tn.fst.sbz.tp3` :

```java
package tn.fst.sbz.tp3;

import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Mapper;

import java.io.IOException;
import java.util.StringTokenizer;

public class WordCountMapper extends Mapper<Object, Text, Text, IntWritable> {

    private final static IntWritable one = new IntWritable(1);
    private Text word = new Text();

    public void map(Object key, Text value, Mapper.Context context)
            throws IOException, InterruptedException {
        StringTokenizer itr = new StringTokenizer(value.toString());

        while (itr.hasMoreTokens()) {
            word.set(itr.nextToken());
            context.write(word, one);
        }
    }
}
```

## Étape 5 : Créer la classe `WordCountReducer.java`

Créez la classe `WordCountReducer.java` dans le package `tn.fst.sbz.tp3` :

```java
package tn.fst.sbz.tp3;

import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Reducer;

import java.io.IOException;

public class WordCountReducer extends Reducer<Text, IntWritable, Text, IntWritable> {

    private IntWritable result = new IntWritable();

    public void reduce(Text key, Iterable<IntWritable> values, Context context)
            throws IOException, InterruptedException {
        int sum = 0;

        for (IntWritable val : values) {
            System.out.println("value: " + val.get());
            sum += val.get();
        }

        System.out.println("--> Sum = " + sum);
        result.set(sum);
        context.write(key, result);
    }
}
```

## Étape 6 : Créer la classe `WordCount.java`

Créez la classe `WordCount.java`.

Le document source indique à cette étape le package `tn.fst.sbz.tp3`, tandis que le code fourni déclare `tn.fst.sbz.tp3`.

```java
package tn.fst.sbz.tp3;

import java.io.IOException;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class WordCount {

    public static void main(String[] args)
            throws IOException, InterruptedException, ClassNotFoundException {

        Configuration conf = new Configuration();

        Job job = Job.getInstance(conf, "word count");
        job.setJarByClass(WordCount.class);
        job.setMapperClass(WordCountMapper.class);
        job.setCombinerClass(WordCountReducer.class);
        job.setReducerClass(WordCountReducer.class);
        job.setOutputKeyClass(Text.class);
        job.setOutputValueClass(IntWritable.class);

        FileInputFormat.addInputPath(job, new Path(args[0]));
        FileOutputFormat.setOutputPath(job, new Path(args[1]));

        System.exit(job.waitForCompletion(true) ? 0 : 1);
    }
}
```

## Étape 7 : Compiler et tester

Compilez le projet, créez le fichier JAR (en spécifiant la classe principale), puis utilisez la ligne de commandes pour le tester.

---

# 2ème partie : Exercices applicatifs

## Exercice 1 — Catégorisation des mots

Soit un document de type texte. Nous souhaitons réaliser une analyse de son contenu permettant la catégorisation de ses mots comme suit :

- **Court** : inférieur à 5 lettres ;
- **Moyen** : de 5 à 10 lettres ;
- **Long** : supérieur à 10 lettres.

Proposez le code Java dans le paradigme MapReduce pour compter le nombre de mots courts, moyens et longs.

## Exercice 2 — Distance maximale par aéroport de départ

Soit un fichier de type CSV décrivant des vols. Le fichier est structuré comme suit :

```text
année;mois;jour;num_vol;depart;arrivée;distance
2008;1;3;N772SW;IAD;TPA;810
2008;1;3;N428WN;IND;BWI;515
2008;1;3;N464WN;IND;BWI;515
2008;1;3;N726SW;IND;JAX;688
2008;1;3;N763SW;IND;LAS;1591
…
```

Nous souhaitons savoir la distance maximale atteinte à partir de chaque aéroport de départ. Par exemple, pour l’aéroport `IND`, la distance maximale atteinte est `1591`. Nous devons avoir comme sortie le couple `(IND, 1591)`.

## Exercice 3 — Nombre d’employés par département

Soit un fichier de type CSV décrivant des employés d’une entreprise. Le fichier est structuré comme suit :

```csv
id,name,age,department,salary
1,Ahmad Ali,30,Engineering,60000
2,Fatima Al-Zahra,25,Marketing,55000
3,Mohammad Hassan,40,Sales,80000
4,Sara Mahmoud,35,Engineering,65000
….
```

Sachant que cette entreprise est structurée en cinq départements, nous souhaitons calculer le nombre d’employés par département.

## Exercice 4 — Nombre d’employés par tranche salariale

Soit un fichier de type CSV décrivant des employés d’une entreprise. Le fichier est structuré comme suit :

```csv
id,name,age,department,salary
1,Ahmad Ali,30,Engineering,60000
2,Fatima Al-Zahra,25,Marketing,55000
3,Mohammad Hassan,40,Sales,80000
4,Sara Mahmoud,35,Engineering,65000
5,Ali Al-Sayed,28,Human Resources,4800
….
```

Nous souhaitons catégoriser les employés par tranches salariales afin de mieux comprendre la distribution des salaires au sein de l’entreprise et identifier les groupes avec des salaires similaires.

Nous cherchons à compter le nombre d’employés par tranche salariale comme suit :

- **Catégorie 1** : moins de 30 000 € ;
- **Catégorie 2** : entre 30 000 et 50 000 € ;
- **Catégorie 3** : entre 50 000 et 70 000 € ;
- **Catégorie 4** : plus de 70 000 €.

## Exercice 5 — Nombre de vols par aéroport de départ

Soit un fichier de type CSV décrivant des vols. Le fichier est structuré comme suit :

```text
année;mois;jour;num_vol;depart;arrivée;distance
2008;1;3;N772SW;IAD;TPA;810
2008;1;3;N428WN;IND;BWI;515
2008;1;3;N612SW;IND;BWI;515
2008;1;3;N464WN;IND;BWI;515
2008;1;3;N726SW;IND;JAX;688
2008;1;3;N763SW;IND;LAS;1591
…
```

Nous souhaitons calculer le nombre de vols en partance de chaque aéroport.

## Exercice 6 — Température moyenne par année

Soit un fichier de type CSV contenant des mesures de températures des années 2000 à 2023 par jour, comme suit :

```csv
Année,Mois,Jour,Température
…
2020,1,1,10.5
2020,1,2,11.3
...
2023,10,01,19.2
2023,10,03,19.8
…
```

Nous souhaitons générer des couples `(Année, TempératureMoyenne)` par une approche MapReduce.

## Exercice 7 — Température maximale par année et date

Soit un fichier de type CSV contenant des mesures de températures des années 2000 à 2023 par jour, comme suit :

```csv
Année,Mois,Jour,Température
…
2020,1,1,10.5
2020,1,2,11.3
2020,1,3,9.8
...
2023,10,01,19.2
2023,10,02,19.5
…
```

Nous souhaitons générer des couples `(Année, (mois, jour, TempératureMaximale))` par une approche MapReduce.