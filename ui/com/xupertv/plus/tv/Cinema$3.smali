.class Lcom/xupertv/plus/tv/Cinema$3;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema;->loadBatch()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/Cinema;

.field private final synthetic val$category:Ljava/lang/String;

.field private final synthetic val$id:I

.field private final synthetic val$k:Ljava/lang/String;

.field private final synthetic val$memory:Ljava/util/List;

.field private final synthetic val$off:I

.field private final synthetic val$q:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema;IILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)V
    .locals 0

    .line 58
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iput p2, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$id:I

    iput p3, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$off:I

    iput-object p4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$k:Ljava/lang/String;

    iput-object p5, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$category:Ljava/lang/String;

    iput-object p6, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$q:Ljava/lang/String;

    iput-object p7, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$memory:Ljava/util/List;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;
    .locals 0

    .line 58
    iget-object p0, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    return-object p0
.end method


# virtual methods
.method public run()V
    .locals 11

    .line 59
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$id:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget v1, v1, Lcom/xupertv/plus/tv/Cinema;->generation:I

    if-eq v0, v1, :cond_0

    return-void

    :cond_0
    new-instance v9, Ljava/util/ArrayList;

    invoke-direct {v9}, Ljava/util/ArrayList;-><init>()V

    .line 60
    iget v1, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$off:I

    .line 62
    nop

    .line 63
    const/4 v2, 0x1

    const/4 v3, 0x0

    const/4 v4, 0x0

    :try_start_0
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$off:I

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget-boolean v0, v0, Lcom/xupertv/plus/tv/Cinema;->memoryMode:Z

    if-nez v0, :cond_1

    goto :goto_1

    :cond_1
    :goto_0
    move v0, v3

    goto :goto_2

    :cond_2
    :goto_1
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    iget-object v5, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$k:Ljava/lang/String;

    iget-object v6, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$category:Ljava/lang/String;

    iget-object v7, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$q:Ljava/lang/String;

    iget v8, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$off:I

    invoke-virtual {v0, v5, v6, v7, v8}, Lcom/xupertv/plus/tv/NativeTvController;->ffTitles(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)Lorg/json/JSONArray;

    move-result-object v4
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    move v0, v2

    .line 64
    :goto_2
    const/16 v5, 0x30

    if-eqz v4, :cond_5

    :try_start_1
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-lez v6, :cond_5

    .line 65
    move v6, v3

    :goto_3
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v7

    if-lt v6, v7, :cond_4

    .line 66
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v6

    add-int/2addr v1, v6

    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-lt v4, v5, :cond_3

    goto :goto_4

    :cond_3
    move v2, v3

    .line 67
    :goto_4
    move v10, v0

    move v6, v1

    move v5, v2

    move v8, v3

    goto/16 :goto_a

    .line 75
    :catch_1
    move-exception v0

    goto/16 :goto_8

    .line 65
    :cond_4
    sget-object v7, Lcom/xupertv/plus/tv/TvItem;->Companion:Lcom/xupertv/plus/tv/TvItem$a;

    invoke-virtual {v4, v6}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v8

    invoke-virtual {v7, v8}, Lcom/xupertv/plus/tv/TvItem$a;->a(Lorg/json/JSONObject;)Lcom/xupertv/plus/tv/TvItem;

    move-result-object v7

    invoke-virtual {v9, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    add-int/lit8 v6, v6, 0x1

    goto :goto_3

    .line 67
    :cond_5
    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$memory:Ljava/util/List;

    invoke-interface {v4}, Ljava/util/List;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_d

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$off:I

    if-eqz v4, :cond_6

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    iget-boolean v4, v4, Lcom/xupertv/plus/tv/Cinema;->memoryMode:Z
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    if-eqz v4, :cond_d

    .line 68
    :cond_6
    nop

    .line 69
    nop

    :goto_5
    :try_start_2
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$memory:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    if-ge v1, v0, :cond_b

    invoke-virtual {v9}, Ljava/util/ArrayList;->size()I

    move-result v0

    if-lt v0, v5, :cond_7

    goto :goto_6

    .line 70
    :cond_7
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$memory:Ljava/util/List;

    invoke-interface {v0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/xupertv/plus/tv/TvItem;

    .line 71
    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$category:Ljava/lang/String;

    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_8

    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$category:Ljava/lang/String;

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getCategory()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v4, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_a

    :cond_8
    iget-object v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$q:Ljava/lang/String;

    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_9

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/TvItem;->getName()Ljava/lang/String;

    move-result-object v4

    sget-object v6, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v4, v6}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v4

    iget-object v6, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$q:Ljava/lang/String;

    invoke-virtual {v4, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v4

    if-eqz v4, :cond_a

    :cond_9
    invoke-virtual {v9, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 69
    :cond_a
    add-int/lit8 v1, v1, 0x1

    goto :goto_5

    .line 73
    :cond_b
    :goto_6
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$memory:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_2

    if-ge v1, v0, :cond_c

    move v0, v2

    goto :goto_7

    :cond_c
    move v0, v3

    .line 75
    :goto_7
    move v5, v0

    move v6, v1

    move v8, v2

    move v10, v3

    goto :goto_a

    :catch_2
    move-exception v0

    move v0, v2

    goto :goto_9

    .line 76
    :cond_d
    move v10, v0

    move v6, v1

    move v5, v3

    move v8, v5

    goto :goto_a

    .line 75
    :goto_8
    move v0, v3

    :goto_9
    move v8, v0

    move v6, v1

    move v10, v2

    move v5, v3

    .line 76
    :goto_a
    nop

    .line 77
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3;->this$0:Lcom/xupertv/plus/tv/Cinema;

    new-instance v2, Lcom/xupertv/plus/tv/Cinema$3$1;

    iget v4, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$id:I

    iget v7, p0, Lcom/xupertv/plus/tv/Cinema$3;->val$off:I

    move-object v3, p0

    invoke-direct/range {v2 .. v10}, Lcom/xupertv/plus/tv/Cinema$3$1;-><init>(Lcom/xupertv/plus/tv/Cinema$3;IZIIZLjava/util/ArrayList;Z)V

    invoke-virtual {v0, v2}, Lcom/xupertv/plus/tv/Cinema;->post(Ljava/lang/Runnable;)Z

    .line 86
    return-void
.end method
