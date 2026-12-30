.class Lcom/xupertv/plus/tv/Cinema$4;
.super Ljava/lang/Object;
.source "Cinema.java"

# interfaces
.implements Ljava/util/Comparator;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xupertv/plus/tv/Cinema;->rebuild()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/Comparator<",
        "Lcom/xupertv/plus/tv/TvItem;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xupertv/plus/tv/Cinema;


# direct methods
.method constructor <init>(Lcom/xupertv/plus/tv/Cinema;)V
    .locals 0

    .line 231
    iput-object p1, p0, Lcom/xupertv/plus/tv/Cinema$4;->this$0:Lcom/xupertv/plus/tv/Cinema;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public compare(Lcom/xupertv/plus/tv/TvItem;Lcom/xupertv/plus/tv/TvItem;)I
    .locals 2

    .line 231
    invoke-virtual {p2}, Lcom/xupertv/plus/tv/TvItem;->getUpdated()J

    move-result-wide v0

    invoke-virtual {p1}, Lcom/xupertv/plus/tv/TvItem;->getUpdated()J

    move-result-wide p1

    invoke-static {v0, v1, p1, p2}, Ljava/lang/Long;->compare(JJ)I

    move-result p1

    return p1
.end method

.method public bridge synthetic compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 0

    .line 1
    check-cast p1, Lcom/xupertv/plus/tv/TvItem;

    check-cast p2, Lcom/xupertv/plus/tv/TvItem;

    invoke-virtual {p0, p1, p2}, Lcom/xupertv/plus/tv/Cinema$4;->compare(Lcom/xupertv/plus/tv/TvItem;Lcom/xupertv/plus/tv/TvItem;)I

    move-result p1

    return p1
.end method
