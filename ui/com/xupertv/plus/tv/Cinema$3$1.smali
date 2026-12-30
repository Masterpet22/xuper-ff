.class Lcom/xupertv/plus/tv/Cinema$3$1;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema$3;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xupertv/plus/tv/Cinema$3;

.field private final synthetic val$bad:Z

.field private final synthetic val$batch:Ljava/util/ArrayList;

.field private final synthetic val$cursor:I

.field private final synthetic val$has:Z

.field private final synthetic val$id:I

.field private final synthetic val$local:Z

.field private final synthetic val$off:I


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema$3;IZIIZLjava/util/ArrayList;Z)V
    .locals 0

    .line 77
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    iput p2, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$id:I

    iput-boolean p3, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$has:Z

    iput p4, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$cursor:I

    iput p5, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$off:I

    iput-boolean p6, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$local:Z

    iput-object p7, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$batch:Ljava/util/ArrayList;

    iput-boolean p8, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$bad:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 78
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$id:I

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget v1, v1, Lcom/xupertv/plus/tv/Cinema;->generation:I

    if-ne v0, v1, :cond_8

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->grid()Z

    move-result v0

    if-eqz v0, :cond_8

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->isAttachedToWindow()Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_2

    .line 79
    :cond_0
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    const/4 v1, 0x0

    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->busy:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$has:Z

    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$cursor:I

    iput v1, v0, Lcom/xupertv/plus/tv/Cinema;->offset:I

    .line 80
    iget v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$off:I

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$local:Z

    iput-boolean v1, v0, Lcom/xupertv/plus/tv/Cinema;->memoryMode:Z

    .line 81
    :cond_1
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$batch:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_2
    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-nez v1, :cond_7

    .line 82
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$bad:Z

    if-eqz v1, :cond_3

    const-string v1, "No se pudo leer el cat\u00e1logo. Pulsa OK para reintentar."

    goto :goto_1

    :cond_3
    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget-object v1, v1, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    invoke-virtual {v1}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_5

    iget-boolean v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->val$has:Z

    if-eqz v1, :cond_4

    const-string v1, "Cargando\u2026"

    goto :goto_1

    :cond_4
    const-string v1, "Sin resultados"

    goto :goto_1

    :cond_5
    const-string v1, ""

    :goto_1
    iput-object v1, v0, Lcom/xupertv/plus/tv/Cinema;->status:Ljava/lang/String;

    .line 83
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-boolean v0, v0, Lcom/xupertv/plus/tv/Cinema;->more:Z

    if-eqz v0, :cond_6

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v0, v0, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    invoke-virtual {v0}, Ljava/util/ArrayList;->size()I

    move-result v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget v1, v1, Lcom/xupertv/plus/tv/Cinema;->x:I

    sub-int/2addr v0, v1

    const/16 v1, 0x10

    if-ge v0, v1, :cond_6

    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    iget-object v1, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v1}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v1

    iget-object v1, v1, Lcom/xupertv/plus/tv/Cinema;->submit:Ljava/lang/Runnable;

    const-wide/16 v2, 0x32

    invoke-virtual {v0, v1, v2, v3}, Lcom/xupertv/plus/tv/Cinema;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 84
    :cond_6
    iget-object v0, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v0}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v0

    invoke-virtual {v0}, Lcom/xupertv/plus/tv/Cinema;->invalidate()V

    .line 85
    return-void

    .line 81
    :cond_7
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/xupertv/plus/tv/TvItem;

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v2}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v2

    iget-object v2, v2, Lcom/xupertv/plus/tv/Cinema;->c:Lcom/xupertv/plus/tv/NativeTvController;

    invoke-virtual {v2, v1}, Lcom/xupertv/plus/tv/NativeTvController;->blocked(Lcom/xupertv/plus/tv/TvItem;)Z

    move-result v2

    if-nez v2, :cond_2

    iget-object v2, p0, Lcom/xupertv/plus/tv/Cinema$3$1;->this$1:Lcom/xupertv/plus/tv/Cinema$3;

    invoke-static {v2}, Lcom/xupertv/plus/tv/Cinema$3;->access$0(Lcom/xupertv/plus/tv/Cinema$3;)Lcom/xupertv/plus/tv/Cinema;

    move-result-object v2

    iget-object v2, v2, Lcom/xupertv/plus/tv/Cinema;->results:Ljava/util/ArrayList;

    invoke-virtual {v2, v1}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto/16 :goto_0

    .line 78
    :cond_8
    :goto_2
    return-void
.end method
